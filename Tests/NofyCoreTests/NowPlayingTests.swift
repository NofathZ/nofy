import Foundation
import Testing

@testable import NofyCore

@MainActor
final class FakeProvider: NowPlayingProvider {
  var next: NowPlayingSnapshot
  var artworkData: Data?
  var snapshotCalls = 0
  var artworkCalls = 0
  var sent: [NowPlayingCommand] = []

  init(_ snapshot: NowPlayingSnapshot = .nothingPlaying, artwork: Data? = nil) {
    next = snapshot
    artworkData = artwork
  }

  func snapshot() async -> NowPlayingSnapshot {
    snapshotCalls += 1
    return next
  }

  func artwork() async -> Data? {
    artworkCalls += 1
    return artworkData
  }

  func send(_ command: NowPlayingCommand) async { sent.append(command) }
}

func sampleInfo(
  source: NowPlayingSource = .music, title: String = "Mean It", playing: Bool = true
) -> NowPlayingInfo {
  NowPlayingInfo(
    source: source, title: title, artist: "LAUV & LANY", album: "How I'm Feeling",
    isPlaying: playing, position: 20, duration: 200,
    fetchedAt: Date(timeIntervalSince1970: 1000))
}

@Suite struct NowPlayingParserTests {
  private let sep = String(NowPlayingParser.separator)

  @Test func parsesAPlayingTrack() {
    let raw = ["playing", "Mean It", "LAUV & LANY", "Album", "20272", "232901"].joined(
      separator: sep)
    let info = NowPlayingParser.parse(raw, source: .music)
    #expect(info?.title == "Mean It")
    #expect(info?.isPlaying == true)
    #expect(info?.position == 20.272)
    #expect(info?.duration == 232.901)
  }

  @Test func keepsPipesAndEmptyFieldsInTitles() {
    let raw = ["paused", "A | B", "", "", "0", "0"].joined(separator: sep)
    let info = NowPlayingParser.parse(raw, source: .spotify)
    #expect(info?.title == "A | B")
    #expect(info?.artist == "")
    #expect(info?.isPlaying == false)
  }

  @Test func rejectsStoppedAndGarbage() {
    #expect(NowPlayingParser.parse("stopped", source: .music) == nil)
    #expect(NowPlayingParser.parse("notrunning", source: .music) == nil)
    #expect(NowPlayingParser.parse("playing\(sep)x", source: .music) == nil)
    let badNumbers = ["playing", "t", "a", "b", "x", "y"].joined(separator: sep)
    #expect(NowPlayingParser.parse(badNumbers, source: .music) == nil)
  }
}

@Suite struct NowPlayingInfoTests {
  @Test func positionAdvancesWhilePlaying() {
    let info = sampleInfo()
    #expect(info.position(at: Date(timeIntervalSince1970: 1010)) == 30)
    #expect(info.progress(at: Date(timeIntervalSince1970: 1010)) == 0.15)
  }

  @Test func positionStaysWhilePausedAndClampsToDuration() {
    let paused = sampleInfo(playing: false)
    #expect(paused.position(at: Date(timeIntervalSince1970: 1100)) == 20)
    #expect(sampleInfo().position(at: Date(timeIntervalSince1970: 5000)) == 200)
  }

  @Test func unknownDurationHasNoProgress() {
    var info = sampleInfo()
    info.duration = 0
    #expect(info.progress(at: Date(timeIntervalSince1970: 1010)) == 0)
  }
}

@MainActor
@Suite struct NowPlayingStoreTests {
  private func makeSettings() -> Settings {
    Settings(defaults: UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!)
  }

  @Test func publishesTheSnapshotAndFetchesArtworkOncePerTrack() async {
    let provider = FakeProvider(.playing(sampleInfo()), artwork: Data([1, 2, 3]))
    let store = NowPlayingStore(provider: provider, settings: makeSettings())
    await store.refresh()
    await store.refresh()
    #expect(store.snapshot.info?.title == "Mean It")
    #expect(store.artwork == Data([1, 2, 3]))
    #expect(provider.artworkCalls == 1)
    provider.next = .playing(sampleInfo(title: "Next song"))
    await store.refresh()
    #expect(provider.artworkCalls == 2)
  }

  @Test func clearsWhenNothingPlays() async {
    let provider = FakeProvider(.playing(sampleInfo()), artwork: Data([1]))
    let store = NowPlayingStore(provider: provider, settings: makeSettings())
    await store.refresh()
    provider.next = .nothingPlaying
    await store.refresh()
    #expect(store.snapshot == .nothingPlaying)
    #expect(store.artwork == nil)
  }

  @Test func disabledSettingNeverAsksTheProvider() async {
    let settings = makeSettings()
    settings.nowPlayingEnabled = false
    let provider = FakeProvider(.playing(sampleInfo()))
    let store = NowPlayingStore(provider: provider, settings: settings)
    await store.refresh()
    #expect(provider.snapshotCalls == 0)
    #expect(store.snapshot == .nothingPlaying)
  }

  @Test func commandsGoToTheProviderThenRefresh() async {
    let provider = FakeProvider(.playing(sampleInfo()))
    let store = NowPlayingStore(provider: provider, settings: makeSettings())
    await store.send(.next)
    #expect(provider.sent.count == 1)
    #expect(provider.snapshotCalls == 1)
  }

  @Test func pollingLoopRefreshesUntilStopped() async throws {
    let provider = FakeProvider(.playing(sampleInfo()))
    let store = NowPlayingStore(
      provider: provider, settings: makeSettings(), interval: .milliseconds(10))
    store.start()
    #expect(await waitUntil { provider.snapshotCalls >= 3 })
    store.stop()
    try await Task.sleep(for: .milliseconds(30))
    let calls = provider.snapshotCalls
    try await Task.sleep(for: .milliseconds(100))
    #expect(provider.snapshotCalls == calls)
  }
}

@MainActor
@Suite struct CompositeProviderTests {
  @Test func prefersAPlayingSourceOverAPausedOne() async {
    let paused = FakeProvider(.playing(sampleInfo(source: .music, playing: false)))
    let playing = FakeProvider(.playing(sampleInfo(source: .spotify)))
    let composite = CompositeNowPlayingProvider(providers: [paused, playing])
    #expect(await composite.snapshot().info?.source == .spotify)
    await composite.send(.playPause)
    #expect(playing.sent.count == 1)
    #expect(paused.sent.isEmpty)
  }

  @Test func fallsBackToPausedThenDeniedThenNothing() async {
    let paused = FakeProvider(.playing(sampleInfo(playing: false)))
    let denied = FakeProvider(.permissionDenied(.spotify))
    let composite = CompositeNowPlayingProvider(providers: [denied, paused])
    #expect(await composite.snapshot().info?.isPlaying == false)

    let onlyDenied = CompositeNowPlayingProvider(providers: [denied])
    #expect(await onlyDenied.snapshot() == .permissionDenied(.spotify))

    let empty = CompositeNowPlayingProvider(providers: [FakeProvider()])
    #expect(await empty.snapshot() == .nothingPlaying)
    await empty.send(.next)
  }
}

@MainActor @Suite struct StateScriptTests {
  @Test func scriptsHaveNoInlineIfExpression() {
    for (id, source) in [
      ("com.apple.Music", NowPlayingSource.music), ("com.spotify.client", .spotify),
    ] {
      let script = AppleScriptNowPlayingProvider.stateScript(bundleID: id, source: source)
      #expect(!script.contains("(if "))
      #expect(script.contains("player state as text"))
    }
  }
}
