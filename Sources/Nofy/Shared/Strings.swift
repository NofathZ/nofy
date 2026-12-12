enum Strings {
  static let appName = "Nofy"
  static let quit = "Quit Nofy"
  static let showIsland = "Show island"
  static let collapse = "Collapse"
  static let expandIsland = "Expand Nofy island"
  static let collapseIsland = "Collapse island"

  static let tabNowPlaying = "Now Playing"
  static let tabShelf = "Shelf"
  static let tabClipboard = "Clipboard"
  static let comingSoon = "Coming soon"
  static let nowPlayingNothing = "Nothing is playing in Music or Spotify"
  static func nowPlayingDenied(_ app: String) -> String {
    "Allow Nofy to control \(app) in System Settings > Privacy & Security > Automation"
  }
  static let previousTrack = "Previous track"
  static let nextTrack = "Next track"
  static let play = "Play"
  static let pause = "Pause"
  static func shelfDropHere(_ tray: String) -> String { "Drop files into \(tray)" }
  static let shelfClearUnpinned = "Clear unpinned files"
  static let shelfDeleteTray = "Delete tray"
  static let shelfNewTray = "New tray"
  static func shelfPin(_ name: String) -> String { "Pin \(name)" }
  static func shelfUnpin(_ name: String) -> String { "Unpin \(name)" }
  static let settingsShelfTrays = "Shelf trays"
  static let settingsTrayName = "Tray name"
  static func settingsShelfTraysNote(_ max: Int) -> String {
    "Up to \(max) trays. Press Return to rename one. Inbox always exists."
  }
  static let shelfDragOut = "Drag them out again later"
  static let shelfOpenHint = "Opens the file. Drag to move it elsewhere."
  static func shelfRemove(_ name: String) -> String { "Remove \(name) from the shelf" }
  static let openShelf = "Open shelf"
  static let clipboardEmpty = "Copy something and it shows up here"
  static let clipboardClear = "Clear history"
  static let clipboardCopied = "Copied"
  static let clipboardNow = "now"
  static let clipboardCopyHint = "Copies this item again"
  static let clipboardHistory = "Clipboard history"
  static let settingsTitle = "Nofy Settings"
  static let settingsMenu = "Settings…"
  static let settingsIsland = "Island"
  static let settingsFeatures = "Features"
  static let settingsGeneral = "General"
  static let settingsDisplay = "Show island on"
  static let displayMain = "Main display"
  static let displayAll = "All displays without a notch"
  static let settingsStyle = "Island style"
  static let styleFloating = "Floating"
  static let styleAttached = "Attached"
  static let settingsExpand = "Expand the island"
  static let expandHover = "On hover"
  static let expandClick = "On click"
  static let settingsHoverDelay = "Hover delay"
  static let settingsSaveClipboard = "Keep clipboard history after quitting"
  static let settingsSaveClipboardNote =
    "Off by default. When on, copied text is saved on this Mac in Nofy's preferences."
  static let settingsHideFullScreen = "Hide in full-screen apps"
  static let settingsOpenAtLogin = "Open at login"
  static func settingsLoginFailed(_ reason: String) -> String {
    "Could not change the login item: \(reason)"
  }
  static let tabFocus = "Focus"
  static let focusStart = "Start"
  static let focusPause = "Pause"
  static let focusResume = "Resume"
  static let focusReset = "Reset"
  static let focusDone = "Done"
  static func focusMinutes(_ minutes: Int) -> String { "\(minutes) min" }
  static func focusCustom(_ minutes: Int) -> String { "Custom: \(minutes) min" }
  static func focusTimeLeft(_ clock: String) -> String { "Time left \(clock)" }
  static let settingsFocusSound = "Play a sound when the timer ends"
  static let tabHome = "Home"
  static let homeWidgetOff = "Turned off in Settings"
  static func homeOpenPage(_ name: String) -> String { "Open \(name)" }
  static func homeShelfSummary(_ tray: String, _ count: Int) -> String {
    count == 1 ? "\(tray): 1 file" : "\(tray): \(count) files"
  }
  static let settingsHome = "Home page"
  static let settingsHomeLeft = "Left widget"
  static let settingsHomeRight = "Right widget"
  static let presetMusicFocus = "Now Playing + Focus"
  static let presetShelfClipboard = "Shelf + Clipboard"
  static let noTabsEnabled = "Turn a feature on in Settings"
}
