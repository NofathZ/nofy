import AppKit
import NofyCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  let services = AppServices.live()
  private(set) var island: IslandController?
  private var clipboardMonitor: ClipboardMonitor?

  func applicationDidFinishLaunching(_ notification: Notification) {
    island = IslandController(services: services)
    services.nowPlaying.start()
    clipboardMonitor = ClipboardMonitor(store: services.clipboard)
    clipboardMonitor?.start()
  }

  func openSettings() {
    NSApp.activate(ignoringOtherApps: true)
    NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
  }
}

@main
struct NofyApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

  var body: some Scene {
    MenuBarExtra(Strings.appName, systemImage: "capsule.fill") {
      Button(Strings.showIsland) { delegate.island?.showIsland() }
      Button(Strings.openShelf) { delegate.island?.show(.shelf) }
      Button(Strings.clipboardHistory) { delegate.island?.show(.clipboard) }
      Divider()
      Button(Strings.settingsMenu) { delegate.openSettings() }
        .keyboardShortcut(",")
      Button(Strings.quit) { NSApplication.shared.terminate(nil) }
        .keyboardShortcut("q")
    }
    SwiftUI.Settings {
      SettingsView(settings: delegate.services.settings, shelf: delegate.services.shelf)
    }
  }
}
