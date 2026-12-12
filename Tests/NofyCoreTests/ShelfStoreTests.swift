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

  @Test func addsNewestFirstAndSkipsDuplicates() {
    let (store, _) = makeStore(existing: ["/a.txt", "/b.txt"])
    #expect(store.add([URL(fileURLWithPath: "/a.txt")]) == 1)
    #expect(store.add([URL(fileURLWithPath: "/b.txt"), URL(fileURLWithPath: "/a.txt")]) == 1)
    #expect(store.items.map(\.name) == ["b.txt", "a.txt"])
  }

  @Test func ignoresMissingFilesAndWebLinks() {
    let (store, _) = makeStore(existing: ["/a.txt"])
    let added = store.add([URL(fileURLWithPath: "/gone.txt"), URL(string: "https://example.com")!])
    #expect(added == 0)
    #expect(store.items.isEmpty)
  }

  @Test func removeAndClear() {
    let (store, _) = makeStore(existing: ["/a.txt", "/b.txt"])
    store.add([URL(fileURLWithPath: "/a.txt"), URL(fileURLWithPath: "/b.txt")])
    store.remove(store.items[0])
    #expect(store.items.count == 1)
    store.clear()
    #expect(store.items.isEmpty)
  }

  @Test func persistsAndDropsFilesThatVanished() {
    let (first, defaults) = makeStore(existing: ["/a.txt", "/b.txt"])
    first.add([URL(fileURLWithPath: "/a.txt"), URL(fileURLWithPath: "/b.txt")])
    let (second, _) = makeStore(existing: ["/a.txt"], defaults: defaults)
    #expect(second.items.map(\.name) == ["a.txt"])
  }

  @Test func pruneRemovesVanishedFiles() {
    var present: Set<String> = ["/a.txt", "/b.txt"]
    let defaults = UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!
    let store = ShelfStore(defaults: defaults, fileExists: { present.contains($0.path) })
    store.add([URL(fileURLWithPath: "/a.txt"), URL(fileURLWithPath: "/b.txt")])
    present.remove("/a.txt")
    store.prune()
    #expect(store.items.map(\.name) == ["b.txt"])
  }

  @Test func keepsAtMostTheLimit() {
    let paths = (0..<(ShelfLimits.maxItems + 5)).map { "/f\($0).txt" }
    let (store, _) = makeStore(existing: Set(paths))
    store.add(paths.map { URL(fileURLWithPath: $0) })
    #expect(store.items.count == ShelfLimits.maxItems)
  }
}
