import CoreGraphics
import Testing

@testable import NofyCore

@Suite struct IslandMetricsTests {
  @Test func floatingIsTheDefaultStyle() {
    #expect(IslandStyle.default == .floating)
  }

  @Test func attachedTouchesTheTopEdge() {
    #expect(IslandMetrics.topGap(for: .attached) == 0)
    #expect(IslandMetrics.topGap(for: .floating) > 0)
  }

  @Test func floatingIdleFitsInsideTheMenuBar() {
    let total = IslandMetrics.topGap(for: .floating) + IslandMetrics.idleHeight(for: .floating)
    #expect(total <= IslandMetrics.attachedIdleHeight)
  }

  @Test func styleRoundTripsThroughItsRawValue() {
    for style in IslandStyle.allCases {
      #expect(IslandStyle(rawValue: style.rawValue) == style)
    }
  }
}

@Suite struct IdleWidthTests {
  @Test func idlePillIsNarrowerThanTheExpandedPanel() {
    #expect(IslandMetrics.idleWidth < IslandMetrics.expandedSize.width / 2)
    #expect(
      IslandGeometry.pillSize(expanded: false, style: .floating).width == IslandMetrics.idleWidth)
  }
}

@Suite struct ExpandedPanelTests {
  @Test func expandedPanelMatchesTheV02Design() {
    #expect(IslandMetrics.expandedSize == CGSize(width: 640, height: 288))
    #expect(IslandMetrics.expandedCornerRadius * 2 <= IslandMetrics.expandedSize.height)
  }

  @Test func panelFrameFitsTheExpandedPillWithShadowRoom() {
    let screen = CGRect(x: 0, y: 0, width: 1920, height: 1080)
    for style in IslandStyle.allCases {
      let frame = IslandGeometry.panelFrame(screenFrame: screen, style: style)
      #expect(frame.width >= IslandMetrics.expandedSize.width + 2 * IslandMetrics.shadowPadding)
      #expect(
        frame.height
          >= IslandMetrics.expandedSize.height + IslandMetrics.topGap(for: style))
    }
  }
}
