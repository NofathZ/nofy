import CoreGraphics

public enum IslandGeometry {
  public static func pillSize(expanded: Bool, style: IslandStyle) -> CGSize {
    expanded
      ? IslandMetrics.expandedSize
      : CGSize(width: IslandMetrics.idleWidth, height: IslandMetrics.idleHeight(for: style))
  }

  public static func cornerRadius(expanded: Bool, style: IslandStyle) -> CGFloat {
    expanded
      ? IslandMetrics.expandedCornerRadius
      : IslandMetrics.idleHeight(for: style) / 2
  }

  public static func panelFrame(screenFrame: CGRect, style: IslandStyle) -> CGRect {
    let pad = IslandMetrics.shadowPadding
    let width = IslandMetrics.expandedSize.width + 2 * pad
    let height = IslandMetrics.topGap(for: style) + IslandMetrics.expandedSize.height + pad
    return CGRect(
      x: screenFrame.midX - width / 2,
      y: screenFrame.maxY - height,
      width: width,
      height: height
    )
  }
}

public struct ScreenInfo: Equatable, Sendable {
  public let hasNotch: Bool
  public let isMain: Bool

  public init(hasNotch: Bool, isMain: Bool) {
    self.hasNotch = hasNotch
    self.isMain = isMain
  }
}

public enum DisplayTargeting {
  public static func targets(screens: [ScreenInfo], choice: DisplayChoice) -> [Int] {
    switch choice {
    case .main:
      return screens.indices.filter { screens[$0].isMain }
    case .all:
      return screens.indices.filter { !screens[$0].hasNotch }
    }
  }
}
