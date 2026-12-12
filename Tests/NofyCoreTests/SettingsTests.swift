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
    #expect(settings.enabledTabs == [.home, .nowPlaying, .focus, .shelf, .clipboard])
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
    #expect(second.enabledTabs == [.home, .nowPlaying, .focus, .clipboard])
  }
}

@MainActor
@Suite struct HomeWidgetSettingsTests {
  private func makeSettings(_ defaults: UserDefaults? = nil) -> Settings {
    Settings(defaults: defaults ?? UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!)
  }

  @Test func defaultsAreNowPlayingAndFocus() {
    let settings = makeSettings()
    #expect(settings.homeLeft == .nowPlaying)
    #expect(settings.homeRight == .focus)
    #expect(settings.homeEnabled)
  }

  @Test func theTwoSlotsNeverHoldTheSameWidget() {
    let settings = makeSettings()
    settings.setHomeWidgets(left: .shelf, right: .shelf)
    #expect(settings.homeLeft != settings.homeRight)
    settings.setHomeLeft(.focus)
    #expect(settings.homeLeft == .focus)
    #expect(settings.homeRight != .focus)
  }

  @Test func pickingTheOtherSlotsWidgetSwapsThem() {
    let settings = makeSettings()
    settings.setHomeLeft(.focus)
    #expect(settings.homeLeft == .focus)
    #expect(settings.homeRight == .nowPlaying)
    settings.setHomeRight(.focus)
    #expect(settings.homeRight == .focus)
    #expect(settings.homeLeft == .nowPlaying)
  }

  @Test func presetsFillBothSlotsAndPersist() {
    let defaults = UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!
    let settings = makeSettings(defaults)
    settings.apply(.shelfAndClipboard)
    let reloaded = makeSettings(defaults)
    #expect(reloaded.homeLeft == .shelf)
    #expect(reloaded.homeRight == .clipboard)
  }

  @Test func aCorruptSavedPairIsRepaired() {
    let defaults = UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!
    defaults.set("shelf", forKey: "homeLeftWidget")
    defaults.set("shelf", forKey: "homeRightWidget")
    let settings = makeSettings(defaults)
    #expect(settings.homeLeft != settings.homeRight)
  }

  @Test func aWidgetIsUnavailableWhenItsFeatureIsOff() {
    let settings = makeSettings()
    settings.focusEnabled = false
    #expect(!settings.isAvailable(.focus))
    #expect(settings.isAvailable(.shelf))
  }
}
