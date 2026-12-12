enum Strings {
  static let appName = "Nofy"
  static let quit = "Quit Nofy"
  static let showIsland = "Show island"
  static let collapse = "Collapse"
  static let expandIsland = "Expand Nofy island"
  static let collapseIsland = "Collapse island"
  static let idleLabel = "Nofy"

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
  static let shelfDropHere = "Drop files here"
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
  static let noTabsEnabled = "Turn a feature on in Settings"
}
