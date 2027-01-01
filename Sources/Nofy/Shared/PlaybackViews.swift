import AppKit
import NofyCore
import SwiftUI

struct PlaybackWaveform: View {
  let info: NowPlayingInfo
  let barCount: Int
  let height: CGFloat
  var spacing: CGFloat = 2

  var body: some View {
    let heights = Waveform.heights(seed: info.title + info.artist, count: barCount)
    TimelineView(.periodic(from: .now, by: 0.5)) { context in
      let played = Waveform.playedBars(progress: info.progress(at: context.date), count: barCount)
      VStack(spacing: 4) {
        HStack(alignment: .center, spacing: spacing) {
          ForEach(heights.indices, id: \.self) { index in
            Capsule()
              .fill(index < played ? Color.white : Color(white: 0.4))
              .frame(maxWidth: .infinity)
              .frame(height: height * heights[index])
          }
        }
        .frame(height: height)
        HStack {
          Text(PlaybackTime.format(info.position(at: context.date)))
          Spacer()
          Text(info.duration > 0 ? PlaybackTime.format(info.duration) : "--:--")
        }
        .font(.system(size: 11).monospacedDigit())
        .foregroundStyle(Color(white: 0.65))
      }
    }
    .accessibilityHidden(true)
  }
}

struct AccentPlayButton: View {
  let isPlaying: Bool
  let size: CGFloat
  let action: () async -> Void

  var body: some View {
    Button {
      Task { await action() }
    } label: {
      Image(systemName: isPlaying ? "pause.fill" : "play.fill")
        .font(.system(size: size * 0.38))
        .foregroundStyle(Color.black)
        .frame(width: size, height: size)
        .background(Color.nofyAccent, in: Circle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(isPlaying ? Strings.pause : Strings.play)
  }
}

struct TrackArtwork: View {
  let data: Data?
  let bundleID: String
  let size: CGFloat

  var body: some View {
    Group {
      if let data, let image = NSImage(data: data) {
        Image(nsImage: image).resizable().scaledToFill()
      } else {
        ZStack {
          Color(white: 0.14)
          if let icon = appIcon {
            Image(nsImage: icon).resizable().scaledToFit().frame(width: size * 0.5)
          } else {
            Image(systemName: "music.note").foregroundStyle(Color(white: 0.55))
          }
        }
      }
    }
    .frame(width: size, height: size)
    .clipShape(RoundedRectangle(cornerRadius: size * 0.16, style: .continuous))
    .accessibilityHidden(true)
  }

  private var appIcon: NSImage? {
    guard !bundleID.isEmpty,
      let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
    else { return nil }
    return NSWorkspace.shared.icon(forFile: url.path)
  }
}
