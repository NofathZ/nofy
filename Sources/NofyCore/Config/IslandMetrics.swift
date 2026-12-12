import CoreGraphics

public enum IslandMetrics {
  public static let idleWidth: CGFloat = 130
  public static let attachedIdleHeight: CGFloat = 28
  public static let floatingIdleHeight: CGFloat = 24
  public static let floatingTopGap: CGFloat = 4
  public static let expandedSize = CGSize(width: 560, height: 220)
  public static let defaultHoverDelayMilliseconds = 300

  public static func idleHeight(for style: IslandStyle) -> CGFloat {
    switch style {
    case .floating: floatingIdleHeight
    case .attached: attachedIdleHeight
    }
  }

  public static func topGap(for style: IslandStyle) -> CGFloat {
    switch style {
    case .floating: floatingTopGap
    case .attached: 0
    }
  }
}

extension IslandMetrics {
  public static let collapseDelay: Duration = .milliseconds(200)
  public static let shadowPadding: CGFloat = 28
  public static let expandedCornerRadius: CGFloat = 26
}

extension IslandMetrics {
  public static let nowPlayingPollInterval: Duration = .seconds(1)
}
