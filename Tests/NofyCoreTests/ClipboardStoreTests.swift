import Foundation
import Testing

@testable import NofyCore

@MainActor
@Suite struct ClipboardStoreTests {
  private func make(save: Bool = false, defaults: UserDefaults? = nil) -> (
    ClipboardStore, Settings, UserDefaults
  ) {
    let defaults = defaults ?? UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!
    let settings = Settings(defaults: defaults)
    settings.saveClipboardHistory = save
    return (ClipboardStore(settings: settings, defaults: defaults), settings, defaults)
  }

  @Test func storesNewestFirstAndMovesDuplicatesToTheTop() {
    let (store, _, _) = make()
    store.ingest(text: "one", pasteboardTypes: [])
    store.ingest(text: "two", pasteboardTypes: [])
    store.ingest(text: "one", pasteboardTypes: [])
    #expect(store.items.map(\.text) == ["one", "two"])
  }

  @Test func skipsConcealedAndTransientItems() {
    let (store, _, _) = make()
    #expect(!store.ingest(text: "secret", pasteboardTypes: [PasteboardPrivacy.concealedType]))
    #expect(
      !store.ingest(
        text: "temp", pasteboardTypes: [PasteboardPrivacy.transientType, "public.utf8-plain-text"]))
    #expect(store.items.isEmpty)
  }

  @Test func skipsBlankAndHugeText() {
    let (store, _, _) = make()
    #expect(!store.ingest(text: "  \n ", pasteboardTypes: []))
    #expect(
      !store.ingest(
        text: String(repeating: "a", count: ClipboardLimits.maxCharacters + 1), pasteboardTypes: [])
    )
    #expect(store.items.isEmpty)
  }

  @Test func keepsAtMostTheLimit() {
    let (store, _, _) = make()
    for index in 0..<(ClipboardLimits.maxItems + 5) {
      store.ingest(text: "item \(index)", pasteboardTypes: [])
    }
    #expect(store.items.count == ClipboardLimits.maxItems)
    #expect(store.items.first?.text == "item \(ClipboardLimits.maxItems + 4)")
  }

  @Test func doesNothingWhenTheFeatureIsOff() {
    let (store, settings, _) = make()
    settings.clipboardEnabled = false
    #expect(!store.ingest(text: "x", pasteboardTypes: []))
  }

  @Test func neverWritesToDiskByDefault() {
    let (store, _, defaults) = make()
    store.ingest(text: "private", pasteboardTypes: [])
    #expect(defaults.data(forKey: "clipboardItems") == nil)
  }

  @Test func writesAndReloadsOnlyWhenTheSettingIsOn() {
    let (store, _, defaults) = make(save: true)
    store.ingest(text: "kept", pasteboardTypes: [])
    #expect(defaults.data(forKey: "clipboardItems") != nil)
    let (reloaded, _, _) = make(save: true, defaults: defaults)
    #expect(reloaded.items.map(\.text) == ["kept"])
  }

  @Test func turningTheSettingOffRemovesTheStoredCopy() {
    let (store, settings, defaults) = make(save: true)
    store.ingest(text: "kept", pasteboardTypes: [])
    settings.saveClipboardHistory = false
    store.syncPersistence()
    #expect(defaults.data(forKey: "clipboardItems") == nil)
    #expect(store.items.count == 1)
  }

  @Test func clearAndRemove() {
    let (store, _, _) = make()
    store.ingest(text: "a", pasteboardTypes: [])
    store.ingest(text: "b", pasteboardTypes: [])
    store.remove(store.items[0])
    #expect(store.items.map(\.text) == ["a"])
    store.clear()
    #expect(store.items.isEmpty)
  }
}
