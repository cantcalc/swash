// Renders the "logo + product name" images that replace Chromium's
// product_logo_name_22 artwork (used by the payment request dialog header).
// Usage: swift scripts/make-logo-name.swift <null-logo.png> <output-dir> [product-name]
import AppKit

let args = CommandLine.arguments
guard args.count == 3 || args.count == 4, let logo = NSImage(contentsOfFile: args[1]) else {
  FileHandle.standardError.write("usage: make-logo-name.swift <logo.png> <out-dir> [name]\n".data(using: .utf8)!)
  exit(1)
}
let outDir = URL(fileURLWithPath: args[2])
let productName = args.count == 4 ? args[3] : "Swash"

func render(scale: CGFloat, color: NSColor, name: String) {
  let height: CGFloat = 22
  let gap: CGFloat = 6
  let font = NSFont.systemFont(ofSize: 16, weight: .semibold)
  let text = NSAttributedString(string: productName, attributes: [.font: font, .foregroundColor: color, .kern: 0.6])
  let textSize = text.size()
  let width = ceil(height + gap + textSize.width)
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(width * scale), pixelsHigh: Int(height * scale),
                             bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                             colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  rep.size = NSSize(width: width, height: height)
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  NSGraphicsContext.current?.imageInterpolation = .high
  logo.draw(in: NSRect(x: 0, y: 0, width: height, height: height))
  text.draw(at: NSPoint(x: height + gap, y: (height - textSize.height) / 2))
  NSGraphicsContext.restoreGraphicsState()
  try! rep.representation(using: .png, properties: [:])!.write(to: outDir.appendingPathComponent(name))
}

let gray = NSColor(srgbRed: 0x5F / 255, green: 0x63 / 255, blue: 0x68 / 255, alpha: 1)
render(scale: 1, color: gray, name: "null-logo-name-22.png")
render(scale: 2, color: gray, name: "null-logo-name-22@2x.png")
render(scale: 1, color: .white, name: "null-logo-name-22-white.png")
render(scale: 2, color: .white, name: "null-logo-name-22-white@2x.png")
