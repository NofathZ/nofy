import Foundation

public enum Waveform {
  public static func heights(seed: String, count: Int) -> [Double] {
    var state: UInt64 = 1_469_598_103_934_665_603
    for byte in seed.utf8 { state = (state ^ UInt64(byte)) &* 1_099_511_628_211 }
    return (0..<max(count, 0)).map { index in
      state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
      let noise = Double(state >> 40) / Double(1 << 24)
      let swell = 0.5 + 0.5 * sin(Double(index) * 0.35 + Double(state & 7))
      return 0.2 + 0.8 * (0.6 * noise + 0.4 * swell)
    }
  }

  public static func playedBars(progress: Double, count: Int) -> Int {
    Int((min(max(progress, 0), 1) * Double(count)).rounded(.down))
  }
}

public enum PlaybackTime {
  public static func format(_ seconds: TimeInterval) -> String {
    let total = max(0, Int(seconds.rounded(.down)))
    return String(format: "%d:%02d", total / 60, total % 60)
  }
}
