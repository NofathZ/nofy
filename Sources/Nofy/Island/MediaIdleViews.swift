import SwiftUI

struct EqualizerBars: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  private let phases: [Double] = [0.0, 1.7, 0.8, 2.5]

  var body: some View {
    TimelineView(.animation(minimumInterval: 1.0 / 20, paused: reduceMotion)) { context in
      let t = context.date.timeIntervalSinceReferenceDate
      HStack(alignment: .center, spacing: 2) {
        ForEach(phases.indices, id: \.self) { index in
          let level = reduceMotion ? 0.6 : 0.5 + 0.5 * sin(t * 6 + phases[index])
          Capsule()
            .fill(Color.nofyAccent)
            .frame(width: 2.5, height: 4 + 10 * level)
        }
      }
      .frame(height: 16)
    }
    .accessibilityHidden(true)
  }
}
