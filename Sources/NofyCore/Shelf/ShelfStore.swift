import Foundation
import Observation

public struct ShelfItem: Identifiable, Equatable, Sendable {
  public let url: URL
  public var id: URL { url }
  public var name: String { url.lastPathComponent }

  public init(url: URL) {
    self.url = url
  }
}

@MainActor
@Observable
public final class ShelfStore {
  private static let key = "shelfPaths"

  public private(set) var items: [ShelfItem] = []

  @ObservationIgnored private let defaults: UserDefaults
  @ObservationIgnored private let fileExists: (URL) -> Bool

  public init(
    defaults: UserDefaults = .standard,
    fileExists: @escaping (URL) -> Bool = { FileManager.default.fileExists(atPath: $0.path) }
  ) {
    self.defaults = defaults
    self.fileExists = fileExists
    let paths = defaults.stringArray(forKey: Self.key) ?? []
    items = paths.map { ShelfItem(url: URL(fileURLWithPath: $0)) }.filter { fileExists($0.url) }
  }

  @discardableResult
  public func add(_ urls: [URL]) -> Int {
    var added = 0
    for url in urls where url.isFileURL && fileExists(url) {
      let standardized = url.standardizedFileURL
      guard !items.contains(where: { $0.url == standardized }) else { continue }
      items.insert(ShelfItem(url: standardized), at: 0)
      added += 1
    }
    if items.count > ShelfLimits.maxItems {
      items.removeLast(items.count - ShelfLimits.maxItems)
    }
    if added > 0 { save() }
    return added
  }

  public func remove(_ item: ShelfItem) {
    items.removeAll { $0 == item }
    save()
  }

  public func clear() {
    items = []
    save()
  }

  public func prune() {
    let kept = items.filter { fileExists($0.url) }
    guard kept.count != items.count else { return }
    items = kept
    save()
  }

  private func save() {
    defaults.set(items.map(\.url.path), forKey: Self.key)
  }
}
