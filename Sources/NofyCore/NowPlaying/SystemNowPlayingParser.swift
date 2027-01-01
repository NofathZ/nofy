import Foundation

/// Parses one line from the media bridge (see `Sources/NofyMediaBridge/bridge.m`).
public enum SystemNowPlayingParser {
  public static let separator: Character = "\u{1F}"

  public static func parse(_ line: String, now: Date = Date()) -> NowPlayingInfo? {
    let parts = line.split(separator: separator, omittingEmptySubsequences: false).map(String.init)
    guard parts.count == 9 else { return nil }
    let state = parts[0]
    guard state == "playing" || state == "paused" else { return nil }
    guard let elapsed = Double(parts[5]), let duration = Double(parts[6]),
      let stamp = Double(parts[7]), let rate = Double(parts[8])
    else { return nil }
    let title = parts[2]
    guard !title.isEmpty || !parts[3].isEmpty else { return nil }

    let isPlaying = state == "playing"
    let length = duration.isFinite && duration > 0 ? duration : 0
    var position = elapsed.isFinite ? max(0, elapsed) : 0
    if isPlaying, stamp.isFinite, rate.isFinite {
      position += max(0, now.timeIntervalSince1970 - stamp) * max(0, rate)
    }
    if length > 0 { position = min(position, length) }

    return NowPlayingInfo(
      source: .system,
      title: title,
      artist: parts[3],
      album: parts[4],
      isPlaying: isPlaying,
      position: position,
      duration: length,
      fetchedAt: now,
      clientBundleID: parts[1].isEmpty ? nil : parts[1]
    )
  }
}
