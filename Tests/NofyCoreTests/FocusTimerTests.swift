import Foundation
import Testing

@testable import NofyCore

@MainActor
final class Clock {
  var time = Date(timeIntervalSince1970: 10_000)
  func advance(_ seconds: TimeInterval) { time = time.addingTimeInterval(seconds) }
}

@MainActor
@Suite struct FocusTimerTests {
  private func make(finishCount: Box? = nil) -> (FocusTimer, Clock, Settings) {
    let clock = Clock()
    let settings = Settings(defaults: UserDefaults(suiteName: "nofy-tests-\(UUID().uuidString)")!)
    let timer = FocusTimer(
      settings: settings, now: { clock.time }, onFinish: { finishCount?.count += 1 })
    return (timer, clock, settings)
  }

  @MainActor final class Box { var count = 0 }

  @Test func idleShowsTheChosenLength() {
    let (timer, clock, _) = make()
    #expect(timer.state == .idle)
    #expect(timer.remaining(at: clock.time) == 1500)
  }

  @Test func runningCountsDownFromAFixedEndTime() {
    let (timer, clock, _) = make()
    timer.start()
    clock.advance(600)
    #expect(timer.remaining(at: clock.time) == 900)
    timer.reset()
  }

  @Test func pauseKeepsTheRemainingTimeAndResumeContinues() {
    let (timer, clock, _) = make()
    timer.start()
    clock.advance(300)
    timer.pause()
    clock.advance(10_000)
    #expect(timer.remaining(at: clock.time) == 1200)
    timer.start()
    clock.advance(200)
    #expect(timer.remaining(at: clock.time) == 1000)
    timer.reset()
  }

  @Test func finishesOnceAndShowsTheBanner() {
    let box = Box()
    let (timer, clock, _) = make(finishCount: box)
    timer.start()
    clock.advance(1499)
    timer.tick()
    #expect(timer.isRunning)
    clock.advance(2)
    timer.tick()
    timer.tick()
    #expect(timer.state == .finished)
    #expect(timer.justFinished)
    #expect(box.count == 1)
    #expect(timer.remaining(at: clock.time) == 0)
  }

  @Test func startingAfterFinishBeginsAFreshRun() {
    let (timer, clock, _) = make()
    timer.start()
    clock.advance(2000)
    timer.tick()
    timer.start()
    #expect(timer.isRunning)
    #expect(!timer.justFinished)
    #expect(timer.remaining(at: clock.time) == 1500)
    timer.reset()
  }

  @Test func lengthIsClampedAndSavedButLockedWhileActive() {
    let (timer, _, settings) = make()
    timer.setDuration(minutes: 0)
    #expect(settings.focusDurationSeconds == FocusLimits.minSeconds)
    timer.setDuration(minutes: 10_000)
    #expect(settings.focusDurationSeconds == FocusLimits.maxSeconds)
    timer.setDuration(minutes: 50)
    timer.start()
    timer.setDuration(minutes: 15)
    #expect(settings.focusDurationSeconds == 3000)
    timer.reset()
  }

  @Test func clockFormatting() {
    #expect(FocusFormat.clock(1500) == "25:00")
    #expect(FocusFormat.clock(59.2) == "01:00")
    #expect(FocusFormat.clock(3661) == "1:01:01")
    #expect(FocusFormat.clock(-5) == "00:00")
  }

  @Test func tickingLoopFinishesTheTimerByItself() async throws {
    let (timer, clock, _) = make()
    timer.start()
    clock.advance(5000)
    try await Task.sleep(for: .milliseconds(600))
    #expect(timer.state == .finished)
  }
}
