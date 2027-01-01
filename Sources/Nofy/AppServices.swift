import AppKit
import NofyCore

@MainActor
struct AppServices {
  let settings: NofyCore.Settings
  let nowPlaying: NowPlayingStore
  let shelf: ShelfStore
  let clipboard: ClipboardStore

  static func live() -> AppServices {
    let settings = NofyCore.Settings()
    return AppServices(
      settings: settings,
      nowPlaying: NowPlayingStore(
        provider: CompositeNowPlayingProvider.standard(
          settings: settings, bridgeLibrary: bridgeLibrary()),
        settings: settings),
      shelf: ShelfStore(),
      clipboard: ClipboardStore(settings: settings)
    )
  }

  /// The media bridge dylib: inside the app bundle, or next to the binary for `swift run`.
  private static func bridgeLibrary() -> URL? {
    [Bundle.main.privateFrameworksURL, Bundle.main.executableURL?.deletingLastPathComponent()]
      .compactMap { $0?.appendingPathComponent(MediaBridgeConfig.libraryName) }
      .first { FileManager.default.fileExists(atPath: $0.path) }
  }
}
