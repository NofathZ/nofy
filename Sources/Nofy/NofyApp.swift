import SwiftUI

@main
struct NofyApp: App {
  var body: some Scene {
    MenuBarExtra("Nofy", systemImage: "capsule.fill") {
      Button("Quit Nofy") { NSApplication.shared.terminate(nil) }
        .keyboardShortcut("q")
    }
  }
}
