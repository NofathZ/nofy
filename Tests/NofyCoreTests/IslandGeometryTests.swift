import CoreGraphics
import Testing

@testable import NofyCore

@Suite struct IslandGeometryTests {
  private let screen = CGRect(x: 0, y: 0, width: 2560, height: 1440)

  @Test func panelIsCenteredAtTheTop() {
    for style in IslandStyle.allCases {
      let frame = IslandGeometry.panelFrame(screenFrame: screen, style: style)
      #expect(frame.midX == screen.midX)
      #expect(frame.maxY == screen.maxY)
    }
  }

  @Test func floatingPanelLeavesRoomForTheGap() {
    let floating = IslandGeometry.panelFrame(screenFrame: screen, style: .floating)
    let attached = IslandGeometry.panelFrame(screenFrame: screen, style: .attached)
    #expect(floating.height - attached.height == IslandMetrics.floatingTopGap)
  }

  @Test func expandedPillFitsInsideThePanel() {
    let frame = IslandGeometry.panelFrame(screenFrame: screen, style: .floating)
    let pill = IslandGeometry.pillSize(expanded: true, style: .floating)
    #expect(pill.width <= frame.width)
    #expect(pill.height + IslandMetrics.floatingTopGap <= frame.height)
  }

  @Test func mainChoiceTargetsTheMainScreenEvenWithANotch() {
    let screens = [
      ScreenInfo(hasNotch: true, isMain: true), ScreenInfo(hasNotch: false, isMain: false),
    ]
    #expect(DisplayTargeting.targets(screens: screens, choice: .main) == [0])
  }

  @Test func allChoiceSkipsNotchedScreens() {
    let screens = [
      ScreenInfo(hasNotch: true, isMain: true), ScreenInfo(hasNotch: false, isMain: false),
    ]
    #expect(DisplayTargeting.targets(screens: screens, choice: .all) == [1])
  }
}
