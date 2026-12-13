// Renders Packaging/AppIcon.svg into Packaging/AppIcon.icns.
// Usage: swift scripts/make-icon.swift   (run from the repository root)
import AppKit
import Foundation

let root = FileManager.default.currentDirectoryPath
let svgURL = URL(fileURLWithPath: "\(root)/Packaging/AppIcon.svg")
let icnsPath = "\(root)/Packaging/AppIcon.icns"

guard let svg = NSImage(contentsOf: svgURL) else {
  FileHandle.standardError.write(Data("Cannot read \(svgURL.path)\n".utf8))
  exit(1)
}

let iconset = FileManager.default.temporaryDirectory
  .appendingPathComponent("AppIcon-\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: iconset) }

// macOS app icons keep the artwork inside an 824 pt square on a 1024 pt canvas.
func render(pixels: Int) -> Data {
  let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)!
  let context = NSGraphicsContext(bitmapImageRep: rep)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = context
  context.imageInterpolation = .high
  let side = CGFloat(pixels)
  let inset = side * 100 / 1024
  svg.draw(
    in: NSRect(x: inset, y: inset, width: side - 2 * inset, height: side - 2 * inset),
    from: .zero, operation: .sourceOver, fraction: 1)
  NSGraphicsContext.restoreGraphicsState()
  return rep.representation(using: .png, properties: [:])!
}

let sizes: [(name: String, pixels: Int)] = [
  ("icon_16x16", 16), ("icon_16x16@2x", 32), ("icon_32x32", 32), ("icon_32x32@2x", 64),
  ("icon_128x128", 128), ("icon_128x128@2x", 256), ("icon_256x256", 256),
  ("icon_256x256@2x", 512), ("icon_512x512", 512), ("icon_512x512@2x", 1024),
]
for size in sizes {
  try render(pixels: size.pixels).write(to: iconset.appendingPathComponent("\(size.name).png"))
}

let tool = Process()
tool.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
tool.arguments = ["-c", "icns", iconset.path, "-o", icnsPath]
try tool.run()
tool.waitUntilExit()
exit(tool.terminationStatus)
