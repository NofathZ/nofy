import Foundation
import Observation

@MainActor
@Observable
public final class NowPlayingStore {
  public private(set) var snapshot: NowPlayingSnapshot = .nothingPlaying
  public private(set) var artwork: Data?

  @ObservationIgnored private let provider: any NowPlayingProvider
  @ObservationIgnored private let settings: Settings
  @ObservationIgnored private let interval: Duration
  @ObservationIgnored private var task: Task<Void, Never>?
  @ObservationIgnored private var artworkKey: String?
  @ObservationIgnored private var artworkRetriesLeft = 0

  public init(
    provider: any NowPlayingProvider, settings: Settings,
    interval: Duration = IslandMetrics.nowPlayingPollInterval
  ) {
    self.provider = provider
    self.settings = settings
    self.interval = interval
  }

  public func start() {
    guard task == nil else { return }
    task = Task { [weak self] in
      while !Task.isCancelled {
        guard let self else { return }
        await self.refresh()
        try? await Task.sleep(for: self.interval)
      }
    }
  }

  public func stop() {
    task?.cancel()
    task = nil
  }

  public func refresh() async {
    guard settings.nowPlayingEnabled else {
      snapshot = .nothingPlaying
      artwork = nil
      artworkKey = nil
      return
    }
    let latest = await provider.snapshot()
    snapshot = latest
    guard let info = latest.info else {
      artwork = nil
      artworkKey = nil
      return
    }
    if info.artworkKey != artworkKey {
      artworkKey = info.artworkKey
      artworkRetriesLeft = IslandMetrics.artworkRetries
      artwork = await provider.artwork()
    } else if artwork == nil, artworkRetriesLeft > 0 {
      artworkRetriesLeft -= 1
      artwork = await provider.artwork()
    }
  }

  public func send(_ command: NowPlayingCommand) async {
    await provider.send(command)
    await refresh()
  }
}
