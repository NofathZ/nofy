import Foundation

public enum NowPlayingSource: String, Sendable, CaseIterable {
  case music
  case spotify
  /// Whatever app the system reports as playing (a browser, for example). Read through
  /// `SystemNowPlayingProvider`; the app's own bundle ID is in `NowPlayingInfo.clientBundleID`.
  case system

  /// The sources Nofy can script directly.
  public static let scriptable: [NowPlayingSource] = [.music, .spotify]

  public var bundleID: String {
    switch self {
    case .music: "com.apple.Music"
    case .spotify: "com.spotify.client"
    case .system: ""
    }
  }

  public var displayName: String {
    switch self {
    case .music: "Music"
    case .spotify: "Spotify"
    case .system: "System"
    }
  }
}

public enum NowPlayingCommand: Sendable {
  case playPause
  case next
  case previous
}

public struct NowPlayingInfo: Equatable, Sendable {
  public var source: NowPlayingSource
  public var title: String
  public var artist: String
  public var album: String
  public var isPlaying: Bool
  public var position: TimeInterval
  public var duration: TimeInterval
  public var fetchedAt: Date
  /// The bundle ID of the app playing, when the source is `.system`.
  public var clientBundleID: String?

  public init(
    source: NowPlayingSource, title: String, artist: String, album: String,
    isPlaying: Bool, position: TimeInterval, duration: TimeInterval, fetchedAt: Date = Date(),
    clientBundleID: String? = nil
  ) {
    self.source = source
    self.title = title
    self.artist = artist
    self.album = album
    self.isPlaying = isPlaying
    self.position = position
    self.duration = duration
    self.fetchedAt = fetchedAt
    self.clientBundleID = clientBundleID
  }

  /// The app to take the icon from.
  public var appBundleID: String { clientBundleID ?? source.bundleID }

  public func position(at date: Date) -> TimeInterval {
    guard isPlaying else { return position }
    let moved = position + max(0, date.timeIntervalSince(fetchedAt))
    return duration > 0 ? min(moved, duration) : moved
  }

  public func progress(at date: Date) -> Double {
    guard duration > 0 else { return 0 }
    return position(at: date) / duration
  }

  public var artworkKey: String { "\(source.rawValue)|\(appBundleID)|\(title)|\(artist)|\(album)" }
}

public enum NowPlayingSnapshot: Equatable, Sendable {
  case nothingPlaying
  case permissionDenied(NowPlayingSource)
  case playing(NowPlayingInfo)

  public var info: NowPlayingInfo? {
    if case .playing(let info) = self { return info }
    return nil
  }
}

@MainActor
public protocol NowPlayingProvider {
  func snapshot() async -> NowPlayingSnapshot
  func artwork() async -> Data?
  func send(_ command: NowPlayingCommand) async
}
