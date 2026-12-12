import NofyCore
import SwiftUI

struct FocusView: View {
  let timer: FocusTimer

  var body: some View {
    VStack(spacing: 10) {
      TimelineView(.periodic(from: .now, by: 0.25)) { context in
        Text(
          timer.justFinished
            ? Strings.focusDone : FocusFormat.clock(timer.remaining(at: context.date))
        )
        .font(.system(size: 64, weight: .semibold).monospacedDigit())
        .accessibilityLabel(
          Strings.focusTimeLeft(FocusFormat.clock(timer.remaining(at: context.date))))
      }
      if !timer.isActive { durationPicker }
      controls
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var durationPicker: some View {
    HStack(spacing: 8) {
      ForEach(FocusLimits.presetMinutes, id: \.self) { minutes in
        let selected = Int(timer.duration) == minutes * 60
        Button(Strings.focusMinutes(minutes)) { timer.setDuration(minutes: minutes) }
          .buttonStyle(.plain)
          .font(.system(size: 12))
          .padding(.horizontal, 12)
          .padding(.vertical, 5)
          .background(selected ? Color.white : Color(white: 0.17), in: Capsule())
          .foregroundStyle(selected ? Color.black : Color.white)
          .accessibilityAddTraits(selected ? .isSelected : [])
      }
      Stepper(
        Strings.focusCustom(Int(timer.duration) / 60),
        value: Binding(
          get: { Int(timer.duration) / 60 },
          set: { timer.setDuration(minutes: $0) }
        ),
        in: FocusLimits.minSeconds / 60...FocusLimits.maxSeconds / 60,
        step: 5
      )
      .font(.system(size: 12))
      .fixedSize()
    }
  }

  private var controls: some View {
    HStack(spacing: 10) {
      Button(primaryTitle) { primaryAction() }
        .buttonStyle(.plain)
        .font(.system(size: 13, weight: .semibold))
        .padding(.horizontal, 22)
        .padding(.vertical, 6)
        .background(Color.white, in: Capsule())
        .foregroundStyle(Color.black)
      if timer.isActive || timer.state == .finished {
        Button(Strings.focusReset) { timer.reset() }
          .buttonStyle(.plain)
          .font(.system(size: 13))
          .padding(.horizontal, 16)
          .padding(.vertical, 6)
          .background(Color(white: 0.17), in: Capsule())
      }
    }
  }

  private var primaryTitle: String {
    switch timer.state {
    case .running: Strings.focusPause
    case .paused: Strings.focusResume
    case .idle, .finished: Strings.focusStart
    }
  }

  private func primaryAction() {
    if timer.isRunning { timer.pause() } else { timer.start() }
  }
}
