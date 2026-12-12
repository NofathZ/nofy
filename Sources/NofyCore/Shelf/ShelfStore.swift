import Foundation
import Observation

public struct ShelfItem: Identifiable, Equatable, Sendable, Codable {
  public let url: URL
  public var isPinned: Bool
  public var id: URL { url }
  public var name: String { url.lastPathComponent }

  public init(url: URL, isPinned: Bool = false) {
    self.url = url
    self.isPinned = isPinned
  }

  private enum CodingKeys: String, CodingKey { case path, isPinned }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    url = URL(fileURLWithPath: try container.decode(String.self, forKey: .path))
    isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(url.path, forKey: .path)
    try container.encode(isPinned, forKey: .isPinned)
  }
}

public struct ShelfTray: Identifiable, Equatable, Sendable, Codable {
  public let id: UUID
  public var name: String
  public let isInbox: Bool
  public fileprivate(set) var storedItems: [ShelfItem]

  public init(id: UUID = UUID(), name: String, isInbox: Bool = false, items: [ShelfItem] = []) {
    self.id = id
    self.name = name
    self.isInbox = isInbox
    self.storedItems = items
  }

  public var items: [ShelfItem] {
    storedItems.filter(\.isPinned) + storedItems.filter { !$0.isPinned }
  }
}

@MainActor
@Observable
public final class ShelfStore {
  private static let traysKey = "shelfTrays"
  private static let legacyKey = "shelfPaths"

  public private(set) var trays: [ShelfTray]
  public var selectedTrayID: UUID

  @ObservationIgnored private let defaults: UserDefaults
  @ObservationIgnored private let fileExists: (URL) -> Bool

  public init(
    defaults: UserDefaults = .standard,
    fileExists: @escaping (URL) -> Bool = { FileManager.default.fileExists(atPath: $0.path) }
  ) {
    self.defaults = defaults
    self.fileExists = fileExists

    var loaded: [ShelfTray] = []
    if let data = defaults.data(forKey: Self.traysKey),
      let saved = try? JSONDecoder().decode([ShelfTray].self, from: data)
    {
      loaded = saved
    } else if let paths = defaults.stringArray(forKey: Self.legacyKey) {
      let items = paths.map { ShelfItem(url: URL(fileURLWithPath: $0)) }
      loaded = [ShelfTray(name: ShelfLimits.inboxName, isInbox: true, items: items)]
    }
    if !loaded.contains(where: \.isInbox) {
      loaded.insert(ShelfTray(name: ShelfLimits.inboxName, isInbox: true), at: 0)
    }
    for index in loaded.indices {
      loaded[index].storedItems = loaded[index].storedItems.filter { fileExists($0.url) }
    }
    let kept = Array(loaded.prefix(ShelfLimits.maxTrays))
    trays = kept
    selectedTrayID = (kept.first(where: \.isInbox) ?? kept[0]).id
    save()
    defaults.removeObject(forKey: Self.legacyKey)
  }

  public var selectedTray: ShelfTray {
    trays.first { $0.id == selectedTrayID } ?? trays[0]
  }

  public var items: [ShelfItem] { selectedTray.items }

  @discardableResult
  public func add(_ urls: [URL], to trayID: UUID? = nil) -> Int {
    guard let index = trayIndex(trayID ?? selectedTrayID) else { return 0 }
    var added = 0
    for url in urls where url.isFileURL && fileExists(url) {
      let standardized = url.standardizedFileURL
      guard !trays[index].storedItems.contains(where: { $0.url == standardized }) else {
        continue
      }
      if trays[index].storedItems.count >= ShelfLimits.maxItems {
        guard
          let oldest = trays[index].storedItems.lastIndex(where: { !$0.isPinned })
        else { break }
        trays[index].storedItems.remove(at: oldest)
      }
      trays[index].storedItems.insert(ShelfItem(url: standardized), at: 0)
      added += 1
    }
    if added > 0 { save() }
    return added
  }

  public func remove(_ item: ShelfItem, from trayID: UUID? = nil) {
    guard let index = trayIndex(trayID ?? selectedTrayID) else { return }
    trays[index].storedItems.removeAll { $0.url == item.url }
    save()
  }

  public func togglePin(_ item: ShelfItem, in trayID: UUID? = nil) {
    guard let index = trayIndex(trayID ?? selectedTrayID),
      let itemIndex = trays[index].storedItems.firstIndex(where: { $0.url == item.url })
    else { return }
    trays[index].storedItems[itemIndex].isPinned.toggle()
    save()
  }

  public func clearUnpinned(in trayID: UUID? = nil) {
    guard let index = trayIndex(trayID ?? selectedTrayID) else { return }
    trays[index].storedItems.removeAll { !$0.isPinned }
    save()
  }

  @discardableResult
  public func createTray(named name: String? = nil) -> ShelfTray? {
    guard trays.count < ShelfLimits.maxTrays else { return nil }
    let wanted = name.map(Self.cleaned) ?? ""
    let final = wanted.isEmpty ? nextDefaultName() : wanted
    guard !nameTaken(final, excluding: nil) else { return nil }
    let tray = ShelfTray(name: final)
    trays.append(tray)
    selectedTrayID = tray.id
    save()
    return tray
  }

  @discardableResult
  public func renameTray(_ id: UUID, to name: String) -> Bool {
    let cleaned = Self.cleaned(name)
    guard let index = trayIndex(id), !cleaned.isEmpty, !nameTaken(cleaned, excluding: id) else {
      return false
    }
    trays[index].name = cleaned
    save()
    return true
  }

  @discardableResult
  public func deleteTray(_ id: UUID) -> Bool {
    guard let index = trayIndex(id), !trays[index].isInbox else { return false }
    trays.remove(at: index)
    if selectedTrayID == id {
      selectedTrayID = trays.first(where: \.isInbox)?.id ?? trays[0].id
    }
    save()
    return true
  }

  public func prune() {
    var changed = false
    for index in trays.indices {
      let kept = trays[index].storedItems.filter { fileExists($0.url) }
      if kept.count != trays[index].storedItems.count {
        trays[index].storedItems = kept
        changed = true
      }
    }
    if changed { save() }
  }

  private func trayIndex(_ id: UUID) -> Int? {
    trays.firstIndex { $0.id == id }
  }

  private func nameTaken(_ name: String, excluding id: UUID?) -> Bool {
    trays.contains { $0.id != id && $0.name.caseInsensitiveCompare(name) == .orderedSame }
  }

  private func nextDefaultName() -> String {
    var number = trays.count + 1
    while nameTaken("Tray \(number)", excluding: nil) { number += 1 }
    return "Tray \(number)"
  }

  private static func cleaned(_ name: String) -> String {
    String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(ShelfLimits.maxNameLength))
  }

  private func save() {
    if let data = try? JSONEncoder().encode(trays) {
      defaults.set(data, forKey: Self.traysKey)
    }
  }
}
