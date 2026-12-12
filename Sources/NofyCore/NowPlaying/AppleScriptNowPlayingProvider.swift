import Foundation

@MainActor
public final class AppleScriptNowPlayingProvider: NowPlayingProvider {
  private let source: NowPlayingSource

  public init(source: NowPlayingSource) {
    self.source = source
  }

  private var bundleID: String {
    switch source {
    case .music: "com.apple.Music"
    case .spotify: "com.spotify.client"
    }
  }

  public func snapshot() async -> NowPlayingSnapshot {
    switch AppleScriptRunner.run(Self.stateScript(bundleID: bundleID, source: source)) {
    case .success(let output):
      guard let info = NowPlayingParser.parse(output, source: source) else {
        return .nothingPlaying
      }
      return .playing(info)
    case .failure(let error):
      return error.isPermissionDenied ? .permissionDenied(source) : .nothingPlaying
    }
  }

  public func artwork() async -> Data? {
    guard source == .music else { return nil }
    let script = """
      if application id "\(bundleID)" is running then
        with timeout of 2 seconds
          tell application id "\(bundleID)"
            try
              return raw data of artwork 1 of current track
            on error
              return ""
            end try
          end tell
        end timeout
      end if
      return ""
      """
    guard case .success(let data) = AppleScriptRunner.runForData(script), !data.isEmpty else {
      return nil
    }
    return data
  }

  public func send(_ command: NowPlayingCommand) async {
    let verb: String
    switch command {
    case .playPause: verb = "playpause"
    case .next: verb = "next track"
    case .previous: verb = "previous track"
    }
    let script = """
      if application id "\(bundleID)" is running then
        with timeout of 2 seconds
          tell application id "\(bundleID)" to \(verb)
        end timeout
      end if
      """
    _ = AppleScriptRunner.run(script)
  }

  static func stateScript(bundleID: String, source: NowPlayingSource) -> String {
    let state: String
    let duration: String
    switch source {
    case .music:
      state = "player state as text"
      duration = "round ((duration of trackRef) * 1000)"
    case .spotify:
      state =
        "(if player state is playing then \"playing\" else if player state is paused then \"paused\" else \"stopped\")"
      duration = "(duration of trackRef)"
    }
    return """
      if application id "\(bundleID)" is running then
        with timeout of 2 seconds
          tell application id "\(bundleID)"
            set stateText to \(state)
            if stateText is not "playing" and stateText is not "paused" then return "stopped"
            set trackRef to current track
            set sepChar to character id 31
            set trackName to ""
            set trackArtist to ""
            set trackAlbum to ""
            set trackDuration to 0
            try
              set trackName to name of trackRef
            end try
            try
              set trackArtist to artist of trackRef
            end try
            try
              set trackAlbum to album of trackRef
            end try
            try
              set trackDuration to \(duration)
            end try
            return stateText & sepChar & trackName & sepChar & trackArtist & sepChar & trackAlbum & sepChar & (round ((player position) * 1000)) & sepChar & trackDuration
          end tell
        end timeout
      end if
      return "notrunning"
      """
  }
}

enum AppleScriptRunner {
  struct Failure: Error {
    let number: Int
    var isPermissionDenied: Bool { number == -1743 }
  }

  @MainActor
  static func run(_ source: String) -> Result<String, Failure> {
    var error: NSDictionary?
    guard let script = NSAppleScript(source: source) else { return .failure(Failure(number: 0)) }
    let result = script.executeAndReturnError(&error)
    if let error {
      return .failure(Failure(number: error[NSAppleScript.errorNumber] as? Int ?? 0))
    }
    return .success(result.stringValue ?? "")
  }

  @MainActor
  static func runForData(_ source: String) -> Result<Data, Failure> {
    var error: NSDictionary?
    guard let script = NSAppleScript(source: source) else { return .failure(Failure(number: 0)) }
    let result = script.executeAndReturnError(&error)
    if let error {
      return .failure(Failure(number: error[NSAppleScript.errorNumber] as? Int ?? 0))
    }
    return .success(result.data)
  }
}
