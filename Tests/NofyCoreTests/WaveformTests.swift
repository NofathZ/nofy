import Testing

@testable import NofyCore

@Suite struct WaveformTests {
  @Test func heightsAreDeterministicAndInRange() {
    let a = Waveform.heights(seed: "Morning Lines", count: 40)
    #expect(a == Waveform.heights(seed: "Morning Lines", count: 40))
    #expect(a.count == 40)
    #expect(a.allSatisfy { $0 >= 0.2 && $0 <= 1.0 })
  }

  @Test func differentTracksGetDifferentShapes() {
    #expect(Waveform.heights(seed: "A", count: 40) != Waveform.heights(seed: "B", count: 40))
  }

  @Test func playedBarsFollowProgressAndClamp() {
    #expect(Waveform.playedBars(progress: 0, count: 40) == 0)
    #expect(Waveform.playedBars(progress: 0.5, count: 40) == 20)
    #expect(Waveform.playedBars(progress: 2, count: 40) == 40)
    #expect(Waveform.playedBars(progress: -1, count: 40) == 0)
  }

  @Test func timeFormatsAsMinutesAndSeconds() {
    #expect(PlaybackTime.format(0) == "0:00")
    #expect(PlaybackTime.format(65.9) == "1:05")
    #expect(PlaybackTime.format(-3) == "0:00")
  }
}

@Suite struct PaletteTests {
  @Test func accentIsAValidColor() {
    let c = Palette.accentRGB
    for v in [c.red, c.green, c.blue] { #expect(v >= 0 && v <= 1) }
    #expect(c.blue > c.red)
  }
}
