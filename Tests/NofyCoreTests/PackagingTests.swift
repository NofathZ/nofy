import Foundation
import Testing

@Suite struct PackagingTests {
  private static let packaging = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("Packaging")

  @Test func infoPlistNamesAnIconThatExists() throws {
    let data = try Data(contentsOf: Self.packaging.appendingPathComponent("Info.plist"))
    let plist = try #require(
      try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
    let icon = try #require(plist["CFBundleIconFile"] as? String)
    let file = Self.packaging.appendingPathComponent("\(icon).icns")
    #expect(FileManager.default.fileExists(atPath: file.path))
  }

  @Test func iconIsARealIcnsFile() throws {
    let data = try Data(contentsOf: Self.packaging.appendingPathComponent("AppIcon.icns"))
    #expect(data.prefix(4) == Data("icns".utf8))
  }
}
