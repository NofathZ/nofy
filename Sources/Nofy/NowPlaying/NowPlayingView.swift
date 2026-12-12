import AppKit
import NofyCore
import SwiftUI

struct NowPlayingView: View {
  let store: NowPlayingStore

  var body: some View {
    switch store.snapshot {
    case .playing(let info):
      playing(info)
    case .permissionDenied(let source):
      message(Strings.nowPlayingDenied(source.displayName))
    case .nothingPlaying:
      message(Strings.nowPlayingNothing)
    }
  }

  private func message(_ text: String) -> some View {
    Text(text)
      .font(.system(size: 13))
      .foregroundStyle(Color(white: 0.65))
      .multilineTextAlignment(.center)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func playing(_ info: NowPlayingInfo) -> some View {
    HStack(spacing: 16) {
      artwork
      VStack(alignment: .leading, spacing: 8) {
        VStack(alignment: .leading, spacing: 2) {
          Text(info.title).font(.system(size: 17, weight: .semibold)).lineLimit(1)
          Text("\(info.artist) · \(info.source.displayName)")
            .font(.system(size: 12))
            .foregroundStyle(Color(white: 0.65))
            .lineLimit(1)
        }
        progress(info)
        controls(info)
      }
    }
  }

  private var artwork: some View {
    Group {
      if let data = store.artwork, let image = NSImage(data: data) {
        Image(nsImage: image).resizable().scaledToFill()
      } else {
        ZStack {
          Color(white: 0.17)
          Image(systemName: "music.note").foregroundStyle(Color(white: 0.55))
        }
      }
    }
    .frame(width: 112, height: 112)
    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    .accessibilityHidden(true)
  }

  private func progress(_ info: NowPlayingInfo) -> some View {
    TimelineView(.periodic(from: .now, by: 1)) { context in
      HStack(spacing: 8) {
        Text(format(info.position(at: context.date)))
        ProgressView(value: info.progress(at: context.date))
          .progressViewStyle(.linear)
          .tint(.white)
        Text(info.duration > 0 ? format(info.duration) : "--:--")
      }
      .font(.system(size: 11).monospacedDigit())
      .foregroundStyle(Color(white: 0.65))
    }
  }

  private func controls(_ info: NowPlayingInfo) -> some View {
    HStack(spacing: 22) {
      Spacer()
      button("backward.fill", Strings.previousTrack) { await store.send(.previous) }
      button(
        info.isPlaying ? "pause.fill" : "play.fill", info.isPlaying ? Strings.pause : Strings.play
      ) {
        await store.send(.playPause)
      }
      button("forward.fill", Strings.nextTrack) { await store.send(.next) }
      Spacer()
    }
  }

  private func button(_ symbol: String, _ label: String, _ action: @escaping () async -> Void)
    -> some View
  {
    Button {
      Task { await action() }
    } label: {
      Image(systemName: symbol).font(.system(size: 16)).frame(width: 32, height: 32)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(label)
  }

  private func format(_ seconds: TimeInterval) -> String {
    let total = Int(seconds.rounded(.down))
    return String(format: "%d:%02d", total / 60, total % 60)
  }
}
