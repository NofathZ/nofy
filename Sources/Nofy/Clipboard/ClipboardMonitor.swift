import AppKit
import NofyCore

@MainActor
final class ClipboardMonitor {
  private let store: ClipboardStore
  private let pasteboard = NSPasteboard.general
  private var lastChangeCount: Int
  private var task: Task<Void, Never>?

  init(store: ClipboardStore) {
    self.store = store
    lastChangeCount = pasteboard.changeCount
  }

  func start() {
    guard task == nil else { return }
    task = Task { [weak self] in
      while !Task.isCancelled {
        self?.tick()
        try? await Task.sleep(for: ClipboardLimits.pollInterval)
      }
    }
  }

  private func tick() {
    store.syncPersistence()
    let count = pasteboard.changeCount
    guard count != lastChangeCount else { return }
    lastChangeCount = count
    let types = pasteboard.types?.map(\.rawValue) ?? []
    guard let text = pasteboard.string(forType: .string) else { return }
    store.ingest(text: text, pasteboardTypes: types)
  }
}
