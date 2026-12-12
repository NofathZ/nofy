import AppKit
import NofyCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  let services = AppServices.live()
  private(set) var island: IslandController?

  func applicationDidFinishLaunching(_ notification: Notification) {
    island = IslandController(services: services)
    services.nowPlaying.start()
  }
}

@main
struct NofyApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

  var body: some Scene {
    MenuBarExtra(Strings.appName, systemImage: "capsule.fill") {
      Button(Strings.showIsland) { delegate.island?.showIsland() }
      Button(Strings.openShelf) { delegate.island?.show(.shelf) }
      Divider()
      Button(Strings.quit) { NSApplication.shared.terminate(nil) }
        .keyboardShortcut("q")
    }
  }
}
