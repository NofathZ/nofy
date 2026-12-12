import AppKit
import NofyCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  let settings: NofyCore.Settings
  let nowPlaying: NowPlayingStore
  private(set) var island: IslandController?

  override init() {
    let settings = NofyCore.Settings()
    self.settings = settings
    nowPlaying = NowPlayingStore(
      provider: CompositeNowPlayingProvider.standard(), settings: settings)
    super.init()
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    island = IslandController(settings: settings, nowPlaying: nowPlaying)
    nowPlaying.start()
  }
}

@main
struct NofyApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

  var body: some Scene {
    MenuBarExtra(Strings.appName, systemImage: "capsule.fill") {
      Button(Strings.showIsland) { delegate.island?.showIsland() }
      Divider()
      Button(Strings.quit) { NSApplication.shared.terminate(nil) }
        .keyboardShortcut("q")
    }
  }
}
