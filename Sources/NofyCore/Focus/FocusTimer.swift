import Foundation
import Observation

public enum FocusState: Equatable, Sendable {
  case idle
  case running(endsAt: Date)
  case paused(remaining: TimeInterval)
  case finished
}

public enum FocusFormat {
  public static func clock(_ seconds: TimeInterval) -> String {
    let total = max(0, Int(seconds.rounded(.up)))
    let hours = total / 3600
    let minutes = (total % 3600) / 60
    let secs = total % 60
    if hours > 0 { return String(format: "%d:%02d:%02d", hours, minutes, secs) }
    return String(format: "%02d:%02d", minutes, secs)
  }
}

@MainActor
@Observable
public final class FocusTimer {
  public private(set) var state: FocusState = .idle
  public private(set) var justFinished = false

  @ObservationIgnored private let settings: Settings
  @ObservationIgnored private let now: () -> Date
  @ObservationIgnored private let onFinish: () -> Void
  @ObservationIgnored private var tickTask: Task<Void, Never>?
  @ObservationIgnored private var bannerTask: Task<Void, Never>?

  public init(
    settings: Settings, now: @escaping () -> Date = Date.init,
    onFinish: @escaping () -> Void = {}
  ) {
    self.settings = settings
    self.now = now
    self.onFinish = onFinish
  }

  public var duration: TimeInterval { TimeInterval(settings.focusDurationSeconds) }

  public var isActive: Bool {
    switch state {
    case .running, .paused: true
    case .idle, .finished: false
    }
  }

  public var isRunning: Bool {
    if case .running = state { return true }
    return false
  }

  public func setDuration(minutes: Int) {
    guard !isActive else { return }
    let seconds = min(max(minutes * 60, FocusLimits.minSeconds), FocusLimits.maxSeconds)
    settings.focusDurationSeconds = seconds
    state = .idle
  }

  public func remaining(at date: Date) -> TimeInterval {
    switch state {
    case .idle: duration
    case .running(let endsAt): max(0, endsAt.timeIntervalSince(date))
    case .paused(let remaining): remaining
    case .finished: 0
    }
  }

  public func start() {
    switch state {
    case .idle, .finished:
      state = .running(endsAt: now().addingTimeInterval(duration))
    case .paused(let remaining):
      state = .running(endsAt: now().addingTimeInterval(remaining))
    case .running:
      return
    }
    clearBanner()
    startTicking()
  }

  public func pause() {
    guard case .running(let endsAt) = state else { return }
    state = .paused(remaining: max(0, endsAt.timeIntervalSince(now())))
    stopTicking()
  }

  public func reset() {
    stopTicking()
    clearBanner()
    state = .idle
  }

  public func tick() {
    guard case .running(let endsAt) = state, now() >= endsAt else { return }
    stopTicking()
    state = .finished
    justFinished = true
    onFinish()
    bannerTask = Task { [weak self] in
      try? await Task.sleep(for: FocusLimits.finishedBannerDuration)
      guard !Task.isCancelled else { return }
      self?.justFinished = false
    }
  }

  private func startTicking() {
    stopTicking()
    tickTask = Task { [weak self] in
      while !Task.isCancelled {
        try? await Task.sleep(for: FocusLimits.tickInterval)
        self?.tick()
      }
    }
  }

  private func stopTicking() {
    tickTask?.cancel()
    tickTask = nil
  }

  private func clearBanner() {
    bannerTask?.cancel()
    bannerTask = nil
    justFinished = false
  }
}
