// Draws a small "not final" corner tag (transparent 1280x720 PNG, bottom-right) for rough cuts
// that use unapproved takes. Usage: swift tag.swift <out.png> <text>
// Editor tooling for production/edits/conform/sc01/rough.sh; no network, no inputs but text.
import AppKit

let args = CommandLine.arguments
guard args.count == 3 else { FileHandle.standardError.write("usage: tag.swift out.png text\n".data(using: .utf8)!); exit(2) }
let (W, H) = (1280, 720)
guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8,
                                 samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                 colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { exit(1) }
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSColor.clear.set()
NSRect(x: 0, y: 0, width: W, height: H).fill()
let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 15, weight: .semibold),
                                            .foregroundColor: NSColor(white: 1, alpha: 0.9)]
let s = NSAttributedString(string: args[2], attributes: attrs)
let size = s.size()
let pad: CGFloat = 7
let box = NSRect(x: CGFloat(W) - size.width - 2 * pad - 14, y: 14, width: size.width + 2 * pad, height: size.height + 2 * pad - 2)
NSColor(white: 0, alpha: 0.5).set()
NSBezierPath(roundedRect: box, xRadius: 5, yRadius: 5).fill()
s.draw(at: NSPoint(x: box.minX + pad, y: box.minY + pad - 1))
NSGraphicsContext.restoreGraphicsState()
guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try png.write(to: URL(fileURLWithPath: args[1]))
