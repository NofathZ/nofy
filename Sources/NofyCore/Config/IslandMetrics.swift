import CoreGraphics

public enum IslandMetrics {
  public static let idleWidth: CGFloat = 130
  public static let idleHeight: CGFloat = 28
  public static let earRadius: CGFloat = 12
  public static let mediaWidth: CGFloat = 200
  public static let expandedSize = CGSize(width: 640, height: 288)
  public static let defaultHoverDelayMilliseconds = 300
}

extension IslandMetrics {
  public static let collapseDelay: Duration = .milliseconds(200)
  public static let shadowPadding: CGFloat = 28
  public static let expandedCornerRadius: CGFloat = 32
}

extension IslandMetrics {
  public static let nowPlayingPollInterval: Duration = .seconds(1)
  /// How many more times to ask for a track's artwork when the first try came back empty (a
  /// browser can publish the title a moment before the image).
  public static let artworkRetries = 3
}
