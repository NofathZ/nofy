import Foundation
import Observation

public enum ExpandTrigger: String, CaseIterable, Sendable {
  case hover
  case click
}

public enum DisplayChoice: String, CaseIterable, Sendable {
  case main
  case all
}

public enum IslandTab: String, CaseIterable, Sendable, Identifiable {
  case nowPlaying
  case focus
  case shelf
  case clipboard

  public var id: String { rawValue }
}

@MainActor
@Observable
public final class Settings {
  private enum Key {
    static let islandStyle = "islandStyle"
    static let expandTrigger = "expandTrigger"
    static let hoverDelayMilliseconds = "hoverDelayMilliseconds"
    static let displayChoice = "displayChoice"
    static let nowPlayingEnabled = "nowPlayingEnabled"
    static let shelfEnabled = "shelfEnabled"
    static let clipboardEnabled = "clipboardEnabled"
    static let hideInFullScreen = "hideInFullScreen"
    static let openAtLogin = "openAtLogin"
    static let saveClipboardHistory = "saveClipboardHistory"
    static let focusEnabled = "focusEnabled"
    static let focusSoundEnabled = "focusSoundEnabled"
    static let focusDurationSeconds = "focusDurationSeconds"
  }

  @ObservationIgnored private let defaults: UserDefaults

  public var islandStyle: IslandStyle {
    didSet { defaults.set(islandStyle.rawValue, forKey: Key.islandStyle) }
  }
  public var expandTrigger: ExpandTrigger {
    didSet { defaults.set(expandTrigger.rawValue, forKey: Key.expandTrigger) }
  }
  public var hoverDelayMilliseconds: Int {
    didSet { defaults.set(hoverDelayMilliseconds, forKey: Key.hoverDelayMilliseconds) }
  }
  public var displayChoice: DisplayChoice {
    didSet { defaults.set(displayChoice.rawValue, forKey: Key.displayChoice) }
  }
  public var nowPlayingEnabled: Bool {
    didSet { defaults.set(nowPlayingEnabled, forKey: Key.nowPlayingEnabled) }
  }
  public var shelfEnabled: Bool {
    didSet { defaults.set(shelfEnabled, forKey: Key.shelfEnabled) }
  }
  public var clipboardEnabled: Bool {
    didSet { defaults.set(clipboardEnabled, forKey: Key.clipboardEnabled) }
  }
  public var hideInFullScreen: Bool {
    didSet { defaults.set(hideInFullScreen, forKey: Key.hideInFullScreen) }
  }
  public var focusEnabled: Bool {
    didSet { defaults.set(focusEnabled, forKey: Key.focusEnabled) }
  }
  public var focusSoundEnabled: Bool {
    didSet { defaults.set(focusSoundEnabled, forKey: Key.focusSoundEnabled) }
  }
  public var focusDurationSeconds: Int {
    didSet { defaults.set(focusDurationSeconds, forKey: Key.focusDurationSeconds) }
  }
  public var saveClipboardHistory: Bool {
    didSet { defaults.set(saveClipboardHistory, forKey: Key.saveClipboardHistory) }
  }
  public var openAtLogin: Bool {
    didSet { defaults.set(openAtLogin, forKey: Key.openAtLogin) }
  }

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    islandStyle =
      defaults.string(forKey: Key.islandStyle).flatMap(IslandStyle.init(rawValue:)) ?? .default
    expandTrigger =
      defaults.string(forKey: Key.expandTrigger).flatMap(ExpandTrigger.init(rawValue:)) ?? .hover
    hoverDelayMilliseconds =
      defaults.object(forKey: Key.hoverDelayMilliseconds) as? Int
      ?? IslandMetrics.defaultHoverDelayMilliseconds
    displayChoice =
      defaults.string(forKey: Key.displayChoice).flatMap(DisplayChoice.init(rawValue:)) ?? .main
    nowPlayingEnabled = defaults.object(forKey: Key.nowPlayingEnabled) as? Bool ?? true
    shelfEnabled = defaults.object(forKey: Key.shelfEnabled) as? Bool ?? true
    clipboardEnabled = defaults.object(forKey: Key.clipboardEnabled) as? Bool ?? true
    hideInFullScreen = defaults.object(forKey: Key.hideInFullScreen) as? Bool ?? true
    openAtLogin = defaults.object(forKey: Key.openAtLogin) as? Bool ?? false
    focusEnabled = defaults.object(forKey: Key.focusEnabled) as? Bool ?? true
    focusSoundEnabled = defaults.object(forKey: Key.focusSoundEnabled) as? Bool ?? true
    let savedFocus = defaults.object(forKey: Key.focusDurationSeconds) as? Int
    focusDurationSeconds = min(
      max(savedFocus ?? FocusLimits.defaultSeconds, FocusLimits.minSeconds), FocusLimits.maxSeconds)
    saveClipboardHistory = defaults.object(forKey: Key.saveClipboardHistory) as? Bool ?? false
  }

  public var enabledTabs: [IslandTab] {
    IslandTab.allCases.filter { isEnabled($0) }
  }

  public func isEnabled(_ tab: IslandTab) -> Bool {
    switch tab {
    case .nowPlaying: nowPlayingEnabled
    case .focus: focusEnabled
    case .shelf: shelfEnabled
    case .clipboard: clipboardEnabled
    }
  }
}
