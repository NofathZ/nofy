import Foundation
import Observation

public struct ClipboardItem: Identifiable, Equatable, Sendable, Codable {
  public let id: UUID
  public let text: String
  public let copiedAt: Date

  public init(id: UUID = UUID(), text: String, copiedAt: Date) {
    self.id = id
    self.text = text
    self.copiedAt = copiedAt
  }
}

public enum PasteboardPrivacy {
  public static let concealedType = "org.nspasteboard.ConcealedType"
  public static let transientType = "org.nspasteboard.TransientType"

  public static func shouldStore(types: [String]) -> Bool {
    !types.contains(concealedType) && !types.contains(transientType)
  }
}

@MainActor
@Observable
public final class ClipboardStore {
  private static let key = "clipboardItems"

  public private(set) var items: [ClipboardItem] = []

  @ObservationIgnored private let settings: Settings
  @ObservationIgnored private let defaults: UserDefaults
  @ObservationIgnored private let now: () -> Date
  @ObservationIgnored private var wasPersisting: Bool

  public init(
    settings: Settings, defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init
  ) {
    self.settings = settings
    self.defaults = defaults
    self.now = now
    wasPersisting = settings.saveClipboardHistory
    if settings.saveClipboardHistory,
      let data = defaults.data(forKey: Self.key),
      let saved = try? JSONDecoder().decode([ClipboardItem].self, from: data)
    {
      items = Array(saved.prefix(ClipboardLimits.maxItems))
    } else {
      defaults.removeObject(forKey: Self.key)
    }
  }

  @discardableResult
  public func ingest(text: String, pasteboardTypes: [String]) -> Bool {
    guard settings.clipboardEnabled,
      PasteboardPrivacy.shouldStore(types: pasteboardTypes),
      !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
      text.count <= ClipboardLimits.maxCharacters
    else { return false }
    items.removeAll { $0.text == text }
    items.insert(ClipboardItem(text: text, copiedAt: now()), at: 0)
    if items.count > ClipboardLimits.maxItems {
      items.removeLast(items.count - ClipboardLimits.maxItems)
    }
    save()
    return true
  }

  public func remove(_ item: ClipboardItem) {
    items.removeAll { $0.id == item.id }
    save()
  }

  public func clear() {
    items = []
    save()
  }

  public func syncPersistence() {
    guard settings.saveClipboardHistory != wasPersisting else { return }
    wasPersisting = settings.saveClipboardHistory
    save()
  }

  private func save() {
    if settings.saveClipboardHistory, let data = try? JSONEncoder().encode(items) {
      defaults.set(data, forKey: Self.key)
    } else {
      defaults.removeObject(forKey: Self.key)
    }
  }
}
