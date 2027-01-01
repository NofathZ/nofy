import Foundation

@MainActor
public final class CompositeNowPlayingProvider: NowPlayingProvider {
  private let providers: [any NowPlayingProvider]
  private var active: (any NowPlayingProvider)?

  public init(providers: [any NowPlayingProvider]) {
    self.providers = providers
  }

  /// Music and Spotify first (documented AppleScript, with artwork), then the system's Now
  /// Playing for everything else, such as a browser tab.
  public static func standard(settings: Settings, bridgeLibrary: URL?)
    -> CompositeNowPlayingProvider
  {
    var providers: [any NowPlayingProvider] = NowPlayingSource.scriptable.map {
      AppleScriptNowPlayingProvider(source: $0)
    }
    providers.append(SystemNowPlayingProvider.standard(library: bridgeLibrary, settings: settings))
    return CompositeNowPlayingProvider(providers: providers)
  }

  public func snapshot() async -> NowPlayingSnapshot {
    var paused: (NowPlayingSnapshot, any NowPlayingProvider)?
    var denied: NowPlayingSnapshot?
    for provider in providers {
      let snapshot = await provider.snapshot()
      switch snapshot {
      case .playing(let info) where info.isPlaying:
        active = provider
        return snapshot
      case .playing:
        if paused == nil { paused = (snapshot, provider) }
      case .permissionDenied:
        denied = denied ?? snapshot
      case .nothingPlaying:
        break
      }
    }
    if let paused {
      active = paused.1
      return paused.0
    }
    active = nil
    return denied ?? .nothingPlaying
  }

  public func artwork() async -> Data? { await active?.artwork() }

  public func send(_ command: NowPlayingCommand) async { await active?.send(command) }
}
