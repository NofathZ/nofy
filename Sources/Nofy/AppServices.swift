import AppKit
import NofyCore

@MainActor
struct AppServices {
  let settings: NofyCore.Settings
  let nowPlaying: NowPlayingStore
  let shelf: ShelfStore
  let clipboard: ClipboardStore
  let focus: FocusTimer

  static func live() -> AppServices {
    let settings = NofyCore.Settings()
    return AppServices(
      settings: settings,
      nowPlaying: NowPlayingStore(
        provider: CompositeNowPlayingProvider.standard(), settings: settings),
      shelf: ShelfStore(),
      clipboard: ClipboardStore(settings: settings),
      focus: FocusTimer(
        settings: settings,
        onFinish: { if settings.focusSoundEnabled { NSSound.beep() } })
    )
  }
}
