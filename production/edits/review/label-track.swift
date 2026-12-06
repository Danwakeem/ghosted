// Burned-in review label track for scene cuts: writes raw RGBA frames (premultiplied alpha),
// one per film frame, for ffmpeg to overlay in the lower-right corner. Editor tooling, 2026-12-05.
// Usage: swift label-track.swift <out.raw> <fps> < clips.txt
//   clips.txt: one clip per line, "row|shot|final(1|0)|frames", in timeline order.
// Prints "<width>x<height>" of the label frames on stdout. Label text: "<row>  <shot>  FINAL|NOT
// FINAL" left, running scene timecode mm:ss:ff right; white for final, amber for not final.
import AppKit

let args = CommandLine.arguments
guard args.count == 3, let fps = Int(args[2]) else {
  FileHandle.standardError.write("usage: label-track.swift out.raw fps < clips.txt\n".data(using: .utf8)!); exit(2)
}
struct Clip { let row: String; let shot: String; let final: Bool; let frames: Int }
var clips: [Clip] = []
while let line = readLine() {
  let f = line.split(separator: "|").map(String.init)
  guard f.count == 4, let n = Int(f[3]), n > 0 else { continue }
  clips.append(Clip(row: f[0], shot: f[1], final: f[2] == "1", frames: n))
}
guard !clips.isEmpty else { FileHandle.standardError.write("no clips\n".data(using: .utf8)!); exit(2) }

let fontSize: CGFloat = 26   // ~3.6% of 720
let font = NSFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .semibold)
let white = NSColor.white
let amber = NSColor(calibratedRed: 1.0, green: 0.71, blue: 0.0, alpha: 1)
func text(_ s: String, _ c: NSColor) -> NSAttributedString {
  NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: c])
}
func label(_ c: Clip) -> String { "\(c.row)  \(c.shot)  \(c.final ? "FINAL" : "NOT FINAL")" }
let total = clips.reduce(0) { $0 + $1.frames }
func tc(_ n: Int) -> String {
  String(format: "%02d:%02d:%02d", n / (fps * 60), (n / fps) % 60, n % fps)
}
// Fixed box size for every frame: the widest label plus the widest timecode.
let padX: CGFloat = 12, gap: CGFloat = 22
let labelW = clips.map { text(label($0), white).size().width }.max()!
let tcW = text(tc(max(0, total - 1)).replacingOccurrences(of: "[0-9]", with: "0", options: .regularExpression), white).size().width
let lineH = ceil(text("Ag", white).size().height)
let W = Int(ceil(padX * 2 + labelW + gap + tcW)), H = Int(lineH + 12)

guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8,
                                 samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                 colorSpaceName: .deviceRGB, bytesPerRow: W * 4, bitsPerPixel: 32) else { exit(1) }
FileManager.default.createFile(atPath: args[1], contents: nil)
guard let out = FileHandle(forWritingAtPath: args[1]) else { exit(1) }
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
var n = 0
for c in clips {
  let color = c.final ? white : amber
  let l = text(label(c), color)
  for _ in 0..<c.frames {
    NSColor.clear.set()
    NSRect(x: 0, y: 0, width: W, height: H).fill(using: .copy)
    NSColor(white: 0, alpha: 0.62).set()
    NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: W, height: H), xRadius: 6, yRadius: 6).fill()
    let y = (CGFloat(H) - lineH) / 2
    l.draw(at: NSPoint(x: padX, y: y))
    let t = text(tc(n), color)
    t.draw(at: NSPoint(x: CGFloat(W) - padX - t.size().width, y: y))
    NSGraphicsContext.current?.flushGraphics()
    out.write(Data(bytes: rep.bitmapData!, count: W * H * 4))
    n += 1
  }
}
NSGraphicsContext.restoreGraphicsState()
out.closeFile()
print("\(W)x\(H)")
