// Matte of Kathy for 1.14 (sc01-sh140 t004 with swapped mouths). Editor, 2026-12-06. macOS only, offline.
// Usage: matte FRAMES_DIR COUNT OUT_MATTE.gray OUT_FG.rgb   (frames are 000.png ...; built by matte.sh)
// 1. Vision's foreground mask finds her (soft and stepped: only used to know roughly where the edge is).
// 2. Her outline against the wall is hair all the way round, dark on a light wall. In a band round Vision's
//    edge, alpha = how far each pixel lies from the local wall colour towards the local hair colour.
// 3. Median of three frames per pixel, so single-frame noise cannot shimmer (she is animated on twos).
// 4. Foreground colours at the edge are rebuilt without the warm wall mixed into them.
// Writes the matte as 8-bit gray and the cleaned foreground as rgb24 (straight, not premultiplied), raw.
import Vision
import CoreImage
import AppKit

let A = CommandLine.arguments
guard A.count == 5, let N = Int(A[2]) else { fatalError("usage: matte frames count matte.gray fg.rgb") }
let W = 1280, H = 720, P = W * H
let ctx = CIContext(options: [.workingColorSpace: NSNull(), .outputColorSpace: NSNull()])

@Sendable func load(_ n: Int) throws -> (rgb: [Float], inside: [Bool]) {
  let url = URL(fileURLWithPath: String(format: "%@/%03d.png", A[1], n))
  let img = CIImage(contentsOf: url, options: [.colorSpace: NSNull()])!
  var px = [UInt8](repeating: 0, count: P * 4)
  ctx.render(img, toBitmap: &px, rowBytes: W * 4, bounds: CGRect(x: 0, y: 0, width: W, height: H), format: .RGBA8, colorSpace: nil)
  let h = VNImageRequestHandler(url: url)
  let r = VNGenerateForegroundInstanceMaskRequest()
  try h.perform([r])
  guard let o = r.results?.first else { fatalError("no subject in frame \(n)") }
  let m = try o.generateScaledMaskForImage(forInstances: o.allInstances, from: h)
  CVPixelBufferLockBaseAddress(m, .readOnly)
  let base = CVPixelBufferGetBaseAddress(m)!, rb = CVPixelBufferGetBytesPerRow(m)
  var ins = [Bool](repeating: false, count: P)
  for y in 0..<H {
    let row = base.advanced(by: y * rb).assumingMemoryBound(to: Float.self)
    for x in 0..<W { ins[y * W + x] = row[x] > 0.5 }
  }
  CVPixelBufferUnlockBaseAddress(m, .readOnly)
  for x in 0..<W { for y in [H - 2, H - 1] { ins[y * W + x] = ins[(H - 3) * W + x] } }  // Vision drops the last rows
  var rgb = [Float](repeating: 0, count: P * 3)
  for i in 0..<P { for c in 0..<3 { rgb[i * 3 + c] = Float(px[i * 4 + c]) } }
  // Vision fills in the last few rows of wall above her head; there only hair can be dark, so take them back by brightness.
  for y in 0..<10 { for x in 0..<W {
    let i = y * W + x
    if ins[i] && rgb[i * 3] * 0.3 + rgb[i * 3 + 1] * 0.59 + rgb[i * 3 + 2] * 0.11 > 112 { ins[i] = false }
  } }
  return (rgb, ins)
}

/// Chamfer distance in pixels to the nearest pixel where `set` is true.
@Sendable func distance(_ set: [Bool]) -> [Float] {
  var d = set.map { $0 ? Float(0) : Float(1e6) }
  let s2 = Float(2).squareRoot()
  for y in 0..<H { for x in 0..<W {
    let i = y * W + x; var v = d[i]
    if x > 0 { v = min(v, d[i - 1] + 1) }
    if y > 0 { v = min(v, d[i - W] + 1); if x > 0 { v = min(v, d[i - W - 1] + s2) }; if x < W - 1 { v = min(v, d[i - W + 1] + s2) } }
    d[i] = v } }
  for y in stride(from: H - 1, through: 0, by: -1) { for x in stride(from: W - 1, through: 0, by: -1) {
    let i = y * W + x; var v = d[i]
    if x < W - 1 { v = min(v, d[i + 1] + 1) }
    if y < H - 1 { v = min(v, d[i + W] + 1); if x < W - 1 { v = min(v, d[i + W + 1] + s2) }; if x > 0 { v = min(v, d[i + W - 1] + s2) } }
    d[i] = v } }
  return d
}

let IN: Float = 8, OUT: Float = 7     // band: this far inside / outside Vision's edge
let RAD = 16                          // how far to look for the local hair and wall colours
struct Frame { var a: [Float]; var fg: [Float] }

@Sendable func key(_ n: Int) throws -> Frame {
  let (rgb, ins) = try load(n)
  let dOut = distance(ins), dIn = distance(ins.map { !$0 })
  var a = [Float](repeating: 0, count: P), fg = rgb
  for y in 0..<H { for x in 0..<W {
    let i = y * W + x
    if ins[i] ? dIn[i] > IN : dOut[i] > OUT { a[i] = ins[i] ? 1 : 0; continue }
    var f = SIMD3<Float>(repeating: 0), b = f; var wf: Float = 0, wb: Float = 0
    for yy in stride(from: max(0, y - RAD), through: min(H - 1, y + RAD), by: 2) {
      for xx in stride(from: max(0, x - RAD), through: min(W - 1, x + RAD), by: 2) {
        let j = yy * W + xx
        let isF = ins[j] && dIn[j] > 5 && dIn[j] < 12, isB = !ins[j] && dOut[j] > 5 && dOut[j] < 14
        if !isF && !isB { continue }
        let c = SIMD3(rgb[j * 3], rgb[j * 3 + 1], rgb[j * 3 + 2])
        let w = 1 / (4 + Float((xx - x) * (xx - x) + (yy - y) * (yy - y)))
        if isF { f += c * w; wf += w } else { b += c * w; wb += w }
      }
    }
    if wb == 0 {  // at the top of the frame only a sliver of wall shows above her hair: sample the wall further off
      for yy in stride(from: max(0, y - 90), through: min(H - 1, y + 90), by: 3) {
        for xx in stride(from: max(0, x - 160), through: min(W - 1, x + 160), by: 3) {
          let j = yy * W + xx
          if ins[j] || dOut[j] < 5 || dOut[j] > 30 { continue }
          let w = 1 / (4 + Float((xx - x) * (xx - x) + (yy - y) * (yy - y)))
          b += SIMD3(rgb[j * 3], rgb[j * 3 + 1], rgb[j * 3 + 2]) * w; wb += w
        }
      }
    }
    if wf == 0 || wb == 0 { a[i] = ins[i] ? 1 : 0; continue }
    f /= wf; b /= wb
    let c = SIMD3(rgb[i * 3], rgb[i * 3 + 1], rgb[i * 3 + 2]), v = f - b
    let t = ((c - b) * v).sum() / max(1, (v * v).sum())
    let e = min(1, max(0, (t - 0.10) / 0.66))        // rim-lit hair is lighter than the hair behind it: call it solid early
    a[i] = e * e * (3 - 2 * e) * 0.35 + e * 0.65
    let k = min(1, max(0, (t - 0.05) / 0.95))
    // Remove the wall from mixed pixels, and lean on the local hair colour where little of her is left.
    let un = (c - b * (1 - k)) / max(k, 0.25)
    let g = un * k * k + f * (1 - k * k)
    for q in 0..<3 { fg[i * 3 + q] = min(255, max(0, min(g[q], max(c[q], f[q])))) }
  } }
  // Outside the matte, carry on with nothing of the wall in it either.
  return Frame(a: a, fg: fg)
}

var fr = [Frame?](repeating: nil, count: N)
let lock = NSLock()
DispatchQueue.concurrentPerform(iterations: N) { n in
  let f = try! key(n); lock.lock(); fr[n] = f; lock.unlock()
}
FileManager.default.createFile(atPath: A[3], contents: nil); FileManager.default.createFile(atPath: A[4], contents: nil)
let om = FileHandle(forWritingAtPath: A[3])!, of = FileHandle(forWritingAtPath: A[4])!
func med(_ a: Float, _ b: Float, _ c: Float) -> Float { max(min(a, b), min(max(a, b), c)) }
for n in 0..<N {
  let p = fr[max(0, n - 1)]!.a, c = fr[n]!.a, q = fr[min(N - 1, n + 1)]!.a
  var m = [UInt8](repeating: 0, count: P), g = [UInt8](repeating: 0, count: P * 3)
  for i in 0..<P { m[i] = UInt8(min(255, max(0, med(p[i], c[i], q[i]) * 255 + 0.5))) }
  for i in 0..<(P * 3) { g[i] = UInt8(min(255, max(0, fr[n]!.fg[i] + 0.5))) }
  om.write(Data(m)); of.write(Data(g))
}
