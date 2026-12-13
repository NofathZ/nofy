import CoreGraphics
import Testing

@testable import NofyCore

@Suite struct IslandGeometryTests {
  private let screen = CGRect(x: 0, y: 0, width: 2560, height: 1440)

  @Test func panelIsCenteredAtTheTop() {
    let frame = IslandGeometry.panelFrame(screenFrame: screen)
    #expect(frame.midX == screen.midX)
    #expect(frame.maxY == screen.maxY)
  }

  @Test func expandedPillFitsInsideThePanel() {
    let frame = IslandGeometry.panelFrame(screenFrame: screen)
    let pill = IslandGeometry.pillSize(expanded: true)
    #expect(pill.width <= frame.width)
    #expect(pill.height <= frame.height)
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
