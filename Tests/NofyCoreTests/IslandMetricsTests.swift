import CoreGraphics
import Testing

@testable import NofyCore

@Suite struct IslandMetricsTests {
  @Test func idlePillIsAsTallAsTheMenuBar() {
    #expect(IslandMetrics.idleHeight == 28)
  }
}

@Suite struct IdleWidthTests {
  @Test func idlePillIsNarrowerThanTheExpandedPanel() {
    #expect(IslandMetrics.idleWidth < IslandMetrics.expandedSize.width / 2)
    #expect(IslandGeometry.pillSize(expanded: false).width == IslandMetrics.idleWidth)
  }
}

@Suite struct MediaPillTests {
  @Test func mediaPillIsWiderThanIdleAndSameHeight() {
    let idle = IslandGeometry.pillSize(expanded: false)
    let media = IslandGeometry.pillSize(expanded: false, media: true)
    #expect(media.width == IslandMetrics.mediaWidth)
    #expect(media.width > idle.width)
    #expect(media.height == idle.height)
    #expect(media.width < IslandMetrics.expandedSize.width)
  }
}

@Suite struct EarTests {
  @Test func earsFitInsideThePanelAndTheIdleHeight() {
    let screen = CGRect(x: 0, y: 0, width: 1920, height: 1080)
    let frame = IslandGeometry.panelFrame(screenFrame: screen)
    #expect(IslandMetrics.expandedSize.width + 2 * IslandMetrics.earRadius <= frame.width)
    #expect(IslandMetrics.earRadius <= IslandMetrics.idleHeight / 2)
  }
}

@Suite struct ExpandedPanelTests {
  @Test func expandedPanelMatchesTheV02Design() {
    #expect(IslandMetrics.expandedSize == CGSize(width: 640, height: 288))
    #expect(IslandMetrics.expandedCornerRadius * 2 <= IslandMetrics.expandedSize.height)
  }

  @Test func panelFrameFitsTheExpandedPillWithShadowRoom() {
    let screen = CGRect(x: 0, y: 0, width: 1920, height: 1080)
    let frame = IslandGeometry.panelFrame(screenFrame: screen)
    #expect(frame.width >= IslandMetrics.expandedSize.width + 2 * IslandMetrics.shadowPadding)
    #expect(frame.height >= IslandMetrics.expandedSize.height)
  }
}
