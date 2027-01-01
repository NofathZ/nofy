import Foundation
import Testing

@testable import NofyCore

private let sep = "\u{1F}"

private func line(
  state: String = "playing", bundle: String = "com.brave.Browser", title: String = "Song",
  artist: String = "Band", album: String = "", elapsed: String = "10", duration: String = "200",
  stamp: Double = 1_000, rate: String = "1"
) -> String {
  [state, bundle, title, artist, album, elapsed, duration, String(stamp), rate]
    .joined(separator: sep)
}

@Suite struct SystemNowPlayingParserTests {
  private let now = Date(timeIntervalSince1970: 1_004)

  @Test func parsesAPlayingBrowserTrack() throws {
    let info = try #require(SystemNowPlayingParser.parse(line(), now: now))
    #expect(info.source == .system)
    #expect(info.title == "Song")
    #expect(info.artist == "Band")
    #expect(info.isPlaying)
    #expect(info.duration == 200)
    #expect(info.clientBundleID == "com.brave.Browser")
    #expect(info.appBundleID == "com.brave.Browser")
  }

  @Test func playingPositionMovesForwardFromTheTimestamp() throws {
    let info = try #require(
      SystemNowPlayingParser.parse(line(elapsed: "10", stamp: 1_000), now: now))
    #expect(info.position == 14)
  }

  @Test func positionUsesThePlaybackRate() throws {
    let info = try #require(
      SystemNowPlayingParser.parse(line(elapsed: "10", stamp: 1_000, rate: "2"), now: now))
    #expect(info.position == 18)
  }

  @Test func pausedPositionStaysPut() throws {
    let info = try #require(
      SystemNowPlayingParser.parse(line(state: "paused", rate: "0"), now: now))
    #expect(!info.isPlaying)
    #expect(info.position == 10)
  }

  @Test func positionNeverPassesTheDuration() throws {
    let info = try #require(
      SystemNowPlayingParser.parse(line(elapsed: "199", stamp: 900), now: now))
    #expect(info.position == 200)
  }

  @Test func aLiveStreamHasNoDuration() throws {
    let info = try #require(SystemNowPlayingParser.parse(line(duration: "inf"), now: now))
    #expect(info.duration == 0)
    #expect(info.progress(at: now) == 0)
  }

  @Test func aTimestampInTheFutureDoesNotMoveBackwards() throws {
    let info = try #require(
      SystemNowPlayingParser.parse(line(elapsed: "10", stamp: 2_000), now: now))
    #expect(info.position == 10)
  }

  @Test func rejectsEverythingElse() {
    #expect(SystemNowPlayingParser.parse("none", now: now) == nil)
    #expect(SystemNowPlayingParser.parse("", now: now) == nil)
    #expect(SystemNowPlayingParser.parse(line(state: "stopped"), now: now) == nil)
    #expect(SystemNowPlayingParser.parse(line(elapsed: "abc"), now: now) == nil)
    #expect(SystemNowPlayingParser.parse(line(title: "", artist: ""), now: now) == nil)
    #expect(SystemNowPlayingParser.parse("playing\(sep)x", now: now) == nil)
  }

  @Test func aMissingBundleIDFallsBackToNoClient() throws {
    let info = try #require(SystemNowPlayingParser.parse(line(bundle: ""), now: now))
    #expect(info.clientBundleID == nil)
    #expect(info.appBundleID == "")
  }

  @Test func artworkKeyTellsBrowsersApart() throws {
    let brave = try #require(SystemNowPlayingParser.parse(line(bundle: "com.brave.Browser")))
    let safari = try #require(SystemNowPlayingParser.parse(line(bundle: "com.apple.Safari")))
    #expect(brave.artworkKey != safari.artworkKey)
  }
}

@MainActor
private final class Clock {
  var date = Date(timeIntervalSince1970: 1_000)
}

@MainActor @Suite struct SystemNowPlayingProviderTests {
  private func makeSettings() -> Settings {
    Settings(defaults: UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!)
  }

  private func shell(_ script: String) -> BridgeLaunch {
    BridgeLaunch(executable: URL(fileURLWithPath: "/bin/sh"), arguments: ["-c", script])
  }

  private let playingLine =
    "printf 'playing\\037com.brave.Browser\\037Song\\037Band\\037\\0370\\037200\\0371000\\0371\\n'"

  private func tempFile() -> URL {
    FileManager.default.temporaryDirectory.appendingPathComponent("nofy-\(UUID().uuidString)")
  }

  /// Polls `snapshot()` until the helper's first line shows up, or gives up after 5 seconds.
  private func firstInfo(_ provider: SystemNowPlayingProvider) async -> NowPlayingInfo? {
    let deadline = ContinuousClock.now + .seconds(5)
    while ContinuousClock.now < deadline {
      if let info = await provider.snapshot().info { return info }
      try? await Task.sleep(for: .milliseconds(10))
    }
    return nil
  }

  private func provider(
    _ script: String?, settings: Settings? = nil, clock: Clock = Clock(),
    command: @escaping (NowPlayingCommand) -> BridgeLaunch? = { _ in nil }
  ) -> SystemNowPlayingProvider {
    SystemNowPlayingProvider(
      settings: settings ?? makeSettings(), streamLaunch: script.map(shell),
      commandLaunch: command, now: { clock.date })
  }

  @Test func showsWhatTheHelperPrints() async {
    let provider = provider("\(playingLine); sleep 30")
    defer { provider.shutdown() }
    let info = await firstInfo(provider)
    #expect(info?.title == "Song")
    #expect(info?.artist == "Band")
    #expect(info?.clientBundleID == "com.brave.Browser")
    #expect(await provider.artwork() == nil)
  }

  @Test func aNoneLineMeansNothingPlaying() async throws {
    let provider = provider("echo none; sleep 30")
    defer { provider.shutdown() }
    _ = await provider.snapshot()
    try await Task.sleep(for: .milliseconds(300))
    #expect(await provider.snapshot() == .nothingPlaying)
  }

  @Test func withoutALibraryItReportsNothing() async {
    let provider = provider(nil)
    #expect(await provider.snapshot() == .nothingPlaying)
  }

  @Test func aProgramThatCannotStartReportsNothing() async {
    let provider = SystemNowPlayingProvider(
      settings: makeSettings(),
      streamLaunch: BridgeLaunch(
        executable: URL(fileURLWithPath: "/nonexistent/perl"), arguments: []),
      commandLaunch: { _ in nil })
    #expect(await provider.snapshot() == .nothingPlaying)
    #expect(await provider.snapshot() == .nothingPlaying)
  }

  @Test func theSettingTurnsItOffAndOnAgain() async {
    let settings = makeSettings()
    let provider = provider("\(playingLine); sleep 30", settings: settings)
    defer { provider.shutdown() }
    #expect(await firstInfo(provider) != nil)

    settings.browserMediaEnabled = false
    #expect(await provider.snapshot() == .nothingPlaying)
    await provider.send(.next)

    settings.browserMediaEnabled = true
    #expect(await firstInfo(provider) != nil)
  }

  @Test func aLineThatIsTooOldIsIgnored() async {
    let clock = Clock()
    let provider = provider("\(playingLine); sleep 30", clock: clock)
    defer { provider.shutdown() }
    #expect(await firstInfo(provider) != nil)
    clock.date = clock.date.addingTimeInterval(MediaBridgeConfig.staleAfter + 1)
    #expect(await provider.snapshot() == .nothingPlaying)
  }

  @Test func aHelperThatExitsIsRestartedButNotInATightLoop() async throws {
    let counter = tempFile()
    defer { try? FileManager.default.removeItem(at: counter) }
    let clock = Clock()
    let provider = provider("echo x >> '\(counter.path)'; echo none", clock: clock)
    defer { provider.shutdown() }
    func launches() -> Int {
      ((try? String(contentsOf: counter, encoding: .utf8)) ?? "").split(separator: "\n").count
    }

    _ = await provider.snapshot()
    #expect(await waitUntil { launches() == 1 })
    try await Task.sleep(for: .milliseconds(300))

    _ = await provider.snapshot()
    try await Task.sleep(for: .milliseconds(300))
    #expect(launches() == 1)

    clock.date = clock.date.addingTimeInterval(MediaBridgeConfig.restartDelay + 1)
    _ = await provider.snapshot()
    #expect(await waitUntil { launches() == 2 })
  }

  @Test func commandsStartTheSendHelperWithTheRightNumber() async {
    let out = tempFile()
    defer { try? FileManager.default.removeItem(at: out) }
    let provider = provider(nil) { command in
      BridgeLaunch(
        executable: URL(fileURLWithPath: "/bin/sh"),
        arguments: ["-c", "echo \"$NOFY_MR_COMMAND\" >> '\(out.path)'"],
        environment: ["NOFY_MR_COMMAND": String(MediaBridgeConfig.commandNumber(command))])
    }
    await provider.send(.playPause)
    await provider.send(.next)
    await provider.send(.previous)
    #expect(
      await waitUntil {
        ((try? String(contentsOf: out, encoding: .utf8)) ?? "").split(separator: "\n").sorted()
          == ["2", "4", "5"]
      })
  }

  @Test func theRealLaunchUsesApplesPerlAndPassesPathsInTheEnvironment() {
    let library = URL(fileURLWithPath: "/tmp/libNofyMediaBridge.dylib")
    let provider = SystemNowPlayingProvider.standard(library: library, settings: makeSettings())
    #expect(MediaBridgeConfig.hostExecutable.path == "/usr/bin/perl")
    #expect(MediaBridgeConfig.hostScript.contains("$ENV{NOFY_BRIDGE}"))
    #expect(MediaBridgeConfig.commandNumber(.playPause) == 2)
    #expect(MediaBridgeConfig.commandNumber(.next) == 4)
    #expect(MediaBridgeConfig.commandNumber(.previous) == 5)
    provider.shutdown()
  }
}

@MainActor @Suite struct BrowserCompositeTests {
  private func info(
    _ source: NowPlayingSource, playing: Bool, title: String
  ) -> NowPlayingSnapshot {
    .playing(
      NowPlayingInfo(
        source: source, title: title, artist: "a", album: "", isPlaying: playing, position: 0,
        duration: 100))
  }

  @Test func aPlayingBrowserBeatsAPausedMusicApp() async {
    let music = FakeProvider(info(.music, playing: false, title: "paused song"))
    let browser = FakeProvider(info(.system, playing: true, title: "tab"))
    let composite = CompositeNowPlayingProvider(providers: [music, browser])
    #expect(await composite.snapshot().info?.title == "tab")
    await composite.send(.next)
    #expect(browser.sent.count == 1)
    #expect(music.sent.isEmpty)
  }

  @Test func musicWinsWhenBothArePlaying() async {
    let music = FakeProvider(info(.music, playing: true, title: "song"))
    let browser = FakeProvider(info(.system, playing: true, title: "tab"))
    let composite = CompositeNowPlayingProvider(providers: [music, browser])
    #expect(await composite.snapshot().info?.title == "song")
  }

  @Test func aPausedBrowserShowsWhenNothingElseIs() async {
    let browser = FakeProvider(info(.system, playing: false, title: "tab"))
    let composite = CompositeNowPlayingProvider(providers: [FakeProvider(), browser])
    #expect(await composite.snapshot().info?.isPlaying == false)
  }

  @Test func onlyMusicAndSpotifyAreScriptable() {
    #expect(NowPlayingSource.scriptable == [.music, .spotify])
  }
}

@MainActor @Suite struct SystemArtworkTests {
  private func settings() -> Settings {
    Settings(defaults: UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!)
  }

  private func shell(_ script: String) -> BridgeLaunch {
    BridgeLaunch(executable: URL(fileURLWithPath: "/bin/sh"), arguments: ["-c", script])
  }

  private func provider(artwork: String?, settings: Settings? = nil) -> SystemNowPlayingProvider {
    SystemNowPlayingProvider(
      settings: settings ?? self.settings(), streamLaunch: nil, artworkLaunch: artwork.map(shell),
      commandLaunch: { _ in nil })
  }

  @Test func returnsTheBytesTheHelperPrints() async {
    let data = await provider(artwork: "printf 'JPEGBYTES'").artwork()
    #expect(data == Data("JPEGBYTES".utf8))
  }

  @Test func binaryBytesSurviveUnchanged() async {
    let data = await provider(artwork: "printf '\\000\\377\\001\\376'").artwork()
    #expect(data == Data([0x00, 0xFF, 0x01, 0xFE]))
  }

  @Test func aHelperThatPrintsNothingMeansNoArtwork() async {
    #expect(await provider(artwork: "true").artwork() == nil)
  }

  @Test func noLaunchMeansNoArtwork() async {
    #expect(await provider(artwork: nil).artwork() == nil)
  }

  @Test func theSettingTurnsArtworkOff() async {
    let settings = settings()
    settings.browserMediaEnabled = false
    #expect(await provider(artwork: "printf 'x'", settings: settings).artwork() == nil)
  }

  @Test func aHelperThatHangsIsKilledAtTheTimeout() async {
    let started = ContinuousClock.now
    let data = await BridgeProcess.collect(shell("sleep 30"), timeout: 0.3)
    #expect(data == nil)
    #expect(ContinuousClock.now - started < .seconds(5))
  }

  @Test func aProgramThatCannotStartMeansNoArtwork() async {
    let missing = BridgeLaunch(executable: URL(fileURLWithPath: "/nonexistent/perl"), arguments: [])
    #expect(await BridgeProcess.collect(missing, timeout: 1) == nil)
  }

  @Test func theRealLaunchAsksTheArtworkFunction() {
    #expect(MediaBridgeConfig.artworkFunction == "nofy_bridge_artwork")
  }
}

@MainActor @Suite struct ArtworkRetryTests {
  private func store(_ provider: FakeProvider) -> NowPlayingStore {
    NowPlayingStore(
      provider: provider,
      settings: Settings(defaults: UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!))
  }

  private func playing() -> NowPlayingSnapshot {
    .playing(
      NowPlayingInfo(
        source: .system, title: "t", artist: "a", album: "", isPlaying: true, position: 0,
        duration: 10, clientBundleID: "com.brave.Browser"))
  }

  @Test func anEmptyFirstTryIsRetriedUntilTheImageArrives() async {
    let provider = FakeProvider(playing(), artwork: nil)
    let store = store(provider)
    await store.refresh()
    await store.refresh()
    #expect(store.artwork == nil)
    provider.artworkData = Data([1, 2, 3])
    await store.refresh()
    #expect(store.artwork == Data([1, 2, 3]))
    let calls = provider.artworkCalls
    await store.refresh()
    await store.refresh()
    #expect(provider.artworkCalls == calls)
  }

  @Test func retriesStopAfterTheLimit() async {
    let provider = FakeProvider(playing(), artwork: nil)
    let store = store(provider)
    for _ in 0..<(IslandMetrics.artworkRetries + 6) { await store.refresh() }
    #expect(provider.artworkCalls == 1 + IslandMetrics.artworkRetries)
  }

  @Test func aNewTrackStartsFreshRetries() async {
    let provider = FakeProvider(playing(), artwork: nil)
    let store = store(provider)
    for _ in 0..<(IslandMetrics.artworkRetries + 2) { await store.refresh() }
    provider.next = .playing(
      NowPlayingInfo(
        source: .system, title: "other", artist: "a", album: "", isPlaying: true, position: 0,
        duration: 10))
    let before = provider.artworkCalls
    await store.refresh()
    #expect(provider.artworkCalls == before + 1)
  }
}
