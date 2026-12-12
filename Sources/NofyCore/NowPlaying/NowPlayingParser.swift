import Foundation

public enum NowPlayingParser {
  public static let separator: Character = "\u{1F}"

  public static func parse(
    _ output: String, source: NowPlayingSource, fetchedAt: Date = Date()
  ) -> NowPlayingInfo? {
    let parts = output.split(separator: separator, omittingEmptySubsequences: false).map(
      String.init)
    guard parts.count == 6 else { return nil }
    let state = parts[0]
    guard state == "playing" || state == "paused" else { return nil }
    guard let positionMs = Double(parts[4]), let durationMs = Double(parts[5]) else {
      return nil
    }
    return NowPlayingInfo(
      source: source,
      title: parts[1],
      artist: parts[2],
      album: parts[3],
      isPlaying: state == "playing",
      position: positionMs / 1000,
      duration: durationMs / 1000,
      fetchedAt: fetchedAt
    )
  }
}
