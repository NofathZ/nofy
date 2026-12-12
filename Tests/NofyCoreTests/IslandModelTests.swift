import Foundation
import Testing

@testable import NofyCore

@MainActor
@Suite struct IslandModelTests {
  private func makeSettings(trigger: ExpandTrigger = .hover) -> Settings {
    let name = "nofy-tests-\(UUID().uuidString)"
    let settings = Settings(defaults: UserDefaults(suiteName: name)!)
    settings.expandTrigger = trigger
    settings.hoverDelayMilliseconds = 20
    return settings
  }

  @Test func hoverExpandsOnlyAfterTheDelay() async throws {
    let model = IslandModel(settings: makeSettings())
    model.hoverChanged(true)
    #expect(!model.isExpanded)
    try await Task.sleep(for: .milliseconds(120))
    #expect(model.isExpanded)
  }

  @Test func leavingBeforeTheDelayCancelsExpansion() async throws {
    let model = IslandModel(settings: makeSettings())
    model.hoverChanged(true)
    model.hoverChanged(false)
    try await Task.sleep(for: .milliseconds(120))
    #expect(!model.isExpanded)
  }

  @Test func hoverIsIgnoredInClickMode() async throws {
    let model = IslandModel(settings: makeSettings(trigger: .click))
    model.hoverChanged(true)
    try await Task.sleep(for: .milliseconds(120))
    #expect(!model.isExpanded)
    model.clicked()
    #expect(model.isExpanded)
  }

  @Test func leavingCollapsesAfterAShortDelay() async throws {
    let model = IslandModel(settings: makeSettings())
    model.expand()
    model.hoverChanged(false)
    #expect(model.isExpanded)
    try await Task.sleep(for: .milliseconds(450))
    #expect(!model.isExpanded)
  }

  @Test func disabledTabIsNeverShown() {
    let settings = makeSettings()
    settings.nowPlayingEnabled = false
    let model = IslandModel(settings: settings)
    model.selectedTab = .nowPlaying
    #expect(model.visibleTab == .home)
  }
}

@MainActor
@Suite struct IslandModelShowTests {
  @Test func showSelectsTheTabAndExpands() {
    let settings = Settings(defaults: UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!)
    let model = IslandModel(settings: settings)
    model.show(.shelf)
    #expect(model.isExpanded)
    #expect(model.visibleTab == .shelf)
  }

  @Test func showIgnoresADisabledTab() {
    let settings = Settings(defaults: UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!)
    settings.shelfEnabled = false
    let model = IslandModel(settings: settings)
    model.show(.shelf)
    #expect(!model.isExpanded)
  }
}
