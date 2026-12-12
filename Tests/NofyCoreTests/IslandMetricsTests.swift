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
