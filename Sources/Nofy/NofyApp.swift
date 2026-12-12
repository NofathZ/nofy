import AppKit
import NofyCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  let settings = NofyCore.Settings()
  private(set) var island: IslandController?

  func applicationDidFinishLaunching(_ notification: Notification) {
    island = IslandController(settings: settings)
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
