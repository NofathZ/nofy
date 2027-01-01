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
    #expect(settings.expandTrigger == .hover)
    #expect(settings.hoverDelayMilliseconds == 300)
    #expect(settings.displayChoice == .main)
    #expect(settings.hideInFullScreen)
    #expect(settings.browserMediaEnabled)
    #expect(!settings.openAtLogin)
    #expect(!settings.saveClipboardHistory)
    #expect(settings.enabledTabs == [.home, .nowPlaying, .shelf, .clipboard])
  }

  @Test func changesPersist() {
    let defaults = makeDefaults()
    let first = Settings(defaults: defaults)
    first.expandTrigger = .click
    first.shelfEnabled = false
    first.browserMediaEnabled = false
    let second = Settings(defaults: defaults)
    #expect(!second.browserMediaEnabled)
    #expect(second.expandTrigger == .click)
    #expect(second.enabledTabs == [.home, .nowPlaying, .clipboard])
  }
}

@MainActor
@Suite struct HomeWidgetSettingsTests {
  private func makeSettings(_ defaults: UserDefaults? = nil) -> Settings {
    Settings(defaults: defaults ?? UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!)
  }

  @Test func defaultsAreNowPlayingAndShelf() {
    let settings = makeSettings()
    #expect(settings.homeLeft == .nowPlaying)
    #expect(settings.homeRight == .shelf)
    #expect(settings.homeEnabled)
  }

  @Test func theTwoSlotsNeverHoldTheSameWidget() {
    let settings = makeSettings()
    settings.setHomeWidgets(left: .shelf, right: .shelf)
    #expect(settings.homeLeft != settings.homeRight)
    settings.setHomeLeft(.clipboard)
    #expect(settings.homeLeft == .clipboard)
    #expect(settings.homeRight != .clipboard)
  }

  @Test func pickingTheOtherSlotsWidgetSwapsThem() {
    let settings = makeSettings()
    settings.setHomeLeft(.shelf)
    #expect(settings.homeLeft == .shelf)
    #expect(settings.homeRight == .nowPlaying)
    settings.setHomeRight(.shelf)
    #expect(settings.homeRight == .shelf)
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
    settings.clipboardEnabled = false
    #expect(!settings.isAvailable(.clipboard))
    #expect(settings.isAvailable(.shelf))
  }
}
