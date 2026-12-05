// Draws a placeholder banner (transparent 1280x720 PNG, text bar at the top) for draft cuts.
// Usage: swift label.swift <out.png> <line1> [line2]
// Editor tooling for production/edits/conform/sc01/conform.sh; no network, no inputs but text.
import AppKit

let args = CommandLine.arguments
guard args.count >= 3 else { FileHandle.standardError.write("usage: label.swift out.png line1 [line2]\n".data(using: .utf8)!); exit(2) }
let (W, H) = (1280, 720)
guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8,
                                 samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                 colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { exit(1) }
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSColor.clear.set()
NSRect(x: 0, y: 0, width: W, height: H).fill()
let lines = Array(args[2...])
let barH = CGFloat(24 + 36 * lines.count)
NSColor(calibratedRed: 0.75, green: 0.05, blue: 0.05, alpha: 0.85).set()
NSRect(x: 0, y: CGFloat(H) - barH, width: CGFloat(W), height: barH).fill()
// A thin red frame around the picture so the placeholder reads at any size.
let frame = NSBezierPath(rect: NSRect(x: 4, y: 4, width: W - 8, height: H - 8))
frame.lineWidth = 8
frame.stroke()
for (i, line) in lines.enumerated() {
  let font = i == 0 ? NSFont.boldSystemFont(ofSize: 30) : NSFont.systemFont(ofSize: 24)
  let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white]
  let s = NSAttributedString(string: line, attributes: attrs)
  s.draw(at: NSPoint(x: 24, y: CGFloat(H) - 14 - CGFloat(36 * (i + 1))))
}
NSGraphicsContext.restoreGraphicsState()
guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try png.write(to: URL(fileURLWithPath: args[1]))
