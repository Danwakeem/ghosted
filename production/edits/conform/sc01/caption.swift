// Draws one line of text on a PNG strip. Editor tooling for previews and contact sheets.
// Usage: swift caption.swift <out.png> <width> <height> <font size> <background alpha 0-1> <text>
import AppKit
let a = CommandLine.arguments
guard a.count == 7, let w = Int(a[2]), let h = Int(a[3]), let fs = Double(a[4]), let al = Double(a[5]),
      let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8, samplesPerPixel: 4,
                                 hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
else { FileHandle.standardError.write("usage: caption.swift out.png w h fontsize alpha text\n".data(using: .utf8)!); exit(2) }
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSColor.clear.set(); NSRect(x: 0, y: 0, width: w, height: h).fill(using: .copy)
NSColor(white: 0, alpha: al).set(); NSRect(x: 0, y: 0, width: w, height: h).fill()
let s = NSAttributedString(string: a[6], attributes: [.font: NSFont.systemFont(ofSize: fs, weight: .semibold), .foregroundColor: NSColor.white])
s.draw(at: NSPoint(x: 12, y: (Double(h) - s.size().height) / 2))
NSGraphicsContext.restoreGraphicsState()
try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[1]))
