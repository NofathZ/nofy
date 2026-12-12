import Foundation
import Testing

@testable import NofyCore

@MainActor
@Suite struct SettingsTests {
  private func makeDefaults() -> UserDefaults {
    let name = "nofy-tests-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: name)!
    defaults.removePersistentDomain(forName: name)
    return defaults
  }

  @Test func defaultsMatchTheDesign() {
    let settings = Settings(defaults: makeDefaults())
    #expect(settings.islandStyle == .floating)
    #expect(settings.expandTrigger == .hover)
    #expect(settings.hoverDelayMilliseconds == 300)
    #expect(settings.displayChoice == .main)
    #expect(settings.hideInFullScreen)
    #expect(!settings.openAtLogin)
    #expect(!settings.saveClipboardHistory)
    #expect(settings.focusEnabled)
    #expect(settings.focusSoundEnabled)
    #expect(settings.focusDurationSeconds == 25 * 60)
    #expect(settings.enabledTabs == [.nowPlaying, .focus, .shelf, .clipboard])
  }

  @Test func changesPersist() {
    let defaults = makeDefaults()
    let first = Settings(defaults: defaults)
    first.islandStyle = .attached
    first.expandTrigger = .click
    first.shelfEnabled = false
    let second = Settings(defaults: defaults)
    #expect(second.islandStyle == .attached)
    #expect(second.expandTrigger == .click)
    #expect(second.enabledTabs == [.nowPlaying, .focus, .clipboard])
  }
}
