import Foundation
import Testing

@testable import NofyCore

@MainActor
@Suite struct ShelfStoreTests {
  private func makeStore(existing: Set<String> = [], defaults: UserDefaults? = nil) -> (
    ShelfStore, UserDefaults
  ) {
    let defaults = defaults ?? UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!
    let store = ShelfStore(defaults: defaults, fileExists: { existing.contains($0.path) })
    return (store, defaults)
  }

  private func url(_ path: String) -> URL { URL(fileURLWithPath: path) }

  @Test func startsWithTheInboxSelected() {
    let (store, _) = makeStore()
    #expect(store.trays.count == 1)
    #expect(store.selectedTray.isInbox)
    #expect(store.selectedTray.name == "Inbox")
  }

  @Test func addsNewestFirstAndSkipsDuplicates() {
    let (store, _) = makeStore(existing: ["/a.txt", "/b.txt"])
    #expect(store.add([url("/a.txt")]) == 1)
    #expect(store.add([url("/b.txt"), url("/a.txt")]) == 1)
    #expect(store.items.map(\.name) == ["b.txt", "a.txt"])
  }

  @Test func ignoresMissingFilesAndWebLinks() {
    let (store, _) = makeStore(existing: ["/a.txt"])
    #expect(store.add([url("/gone.txt"), URL(string: "https://example.com")!]) == 0)
    #expect(store.items.isEmpty)
  }

  @Test func dropsGoToTheSelectedTray() {
    let (store, _) = makeStore(existing: ["/a.txt", "/b.txt"])
    store.add([url("/a.txt")])
    let work = store.createTray(named: "Work")!
    store.add([url("/b.txt")])
    #expect(store.selectedTrayID == work.id)
    #expect(store.items.map(\.name) == ["b.txt"])
    store.selectedTrayID = store.trays[0].id
    #expect(store.items.map(\.name) == ["a.txt"])
  }

  @Test func pinnedItemsComeFirstAndSurviveClear() {
    let (store, _) = makeStore(existing: ["/a.txt", "/b.txt", "/c.txt"])
    store.add([url("/a.txt"), url("/b.txt"), url("/c.txt")])
    store.togglePin(store.items.first { $0.name == "a.txt" }!)
    #expect(store.items.first?.name == "a.txt")
    #expect(store.items.first?.isPinned == true)
    store.clearUnpinned()
    #expect(store.items.map(\.name) == ["a.txt"])
  }

  @Test func removeTakesOneItemOut() {
    let (store, _) = makeStore(existing: ["/a.txt", "/b.txt"])
    store.add([url("/a.txt"), url("/b.txt")])
    store.remove(store.items[0])
    #expect(store.items.count == 1)
  }

  @Test func createdTraysGetDefaultNamesAndAreCapped() {
    let (store, _) = makeStore()
    #expect(store.createTray()?.name == "Tray 2")
    while store.trays.count < ShelfLimits.maxTrays { store.createTray() }
    #expect(store.trays.count == ShelfLimits.maxTrays)
    #expect(store.createTray(named: "One too many") == nil)
  }

  @Test func traysNeedUniqueNonEmptyNames() {
    let (store, _) = makeStore()
    #expect(store.createTray(named: "inbox") == nil)
    let work = store.createTray(named: "  Work  ")!
    #expect(work.name == "Work")
    #expect(!store.renameTray(work.id, to: "  "))
    #expect(!store.renameTray(work.id, to: "INBOX"))
    #expect(store.renameTray(work.id, to: "Design"))
    #expect(store.trays.last?.name == "Design")
    let long = store.createTray(named: String(repeating: "x", count: 100))!
    #expect(long.name.count == ShelfLimits.maxNameLength)
  }

  @Test func inboxCannotBeDeletedAndDeletingTheSelectedTrayFallsBack() {
    let (store, _) = makeStore()
    let inboxID = store.trays[0].id
    #expect(!store.deleteTray(inboxID))
    let work = store.createTray(named: "Work")!
    #expect(store.selectedTrayID == work.id)
    #expect(store.deleteTray(work.id))
    #expect(store.selectedTrayID == inboxID)
  }

  @Test func fullTrayDropsTheOldestUnpinnedAndRefusesWhenAllPinned() {
    let paths = (0..<(ShelfLimits.maxItems + 1)).map { "/f\($0).txt" }
    let (store, _) = makeStore(existing: Set(paths))
    store.add(paths.prefix(ShelfLimits.maxItems).map { url($0) })
    #expect(store.items.count == ShelfLimits.maxItems)
    store.add([url(paths[ShelfLimits.maxItems])])
    #expect(store.items.count == ShelfLimits.maxItems)
    #expect(store.items.first?.name == "f\(ShelfLimits.maxItems).txt")
    #expect(!store.items.contains { $0.name == "f0.txt" })

    for item in store.items { store.togglePin(item) }
    #expect(store.add([url("/f0.txt")]) == 0)
  }

  @Test func persistsTraysPinsAndDropsFilesThatVanished() {
    let (first, defaults) = makeStore(existing: ["/a.txt", "/b.txt"])
    first.add([url("/a.txt"), url("/b.txt")])
    first.togglePin(first.items.first { $0.name == "a.txt" }!)
    first.createTray(named: "Work")
    let (second, _) = makeStore(existing: ["/a.txt"], defaults: defaults)
    #expect(second.trays.map(\.name) == ["Inbox", "Work"])
    #expect(second.trays[0].items.map(\.name) == ["a.txt"])
    #expect(second.trays[0].items.first?.isPinned == true)
  }

  @Test func oldFlatShelfMovesIntoTheInbox() {
    let defaults = UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!
    defaults.set(["/a.txt", "/b.txt"], forKey: "shelfPaths")
    let (store, _) = makeStore(existing: ["/a.txt", "/b.txt"], defaults: defaults)
    #expect(store.trays.count == 1)
    #expect(store.items.map(\.name) == ["a.txt", "b.txt"])
    #expect(defaults.stringArray(forKey: "shelfPaths") == nil)
  }

  @Test func pruneRemovesVanishedFilesFromEveryTray() {
    var present: Set<String> = ["/a.txt", "/b.txt"]
    let defaults = UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!
    let store = ShelfStore(defaults: defaults, fileExists: { present.contains($0.path) })
    store.add([url("/a.txt")])
    store.createTray(named: "Work")
    store.add([url("/b.txt")])
    present.remove("/a.txt")
    present.remove("/b.txt")
    store.prune()
    #expect(store.trays.allSatisfy { $0.items.isEmpty })
  }
}
