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
    VStack(spacing: 18) {
      HStack(spacing: 18) {
        TrackArtwork(data: store.artwork, bundleID: info.appBundleID, size: 96)
        VStack(alignment: .leading, spacing: 3) {
          Text(info.title).font(.system(size: 22, weight: .bold)).lineLimit(1)
          Text("\(info.artist) · \(info.source.displayName)")
            .font(.system(size: 13))
            .foregroundStyle(Color(white: 0.65))
            .lineLimit(1)
        }
        Spacer(minLength: 0)
        controls(info)
      }
      PlaybackWaveform(info: info, barCount: 96, height: 34, spacing: 2)
    }
    .padding(.horizontal, 6)
    .frame(maxHeight: .infinity)
  }

  private func controls(_ info: NowPlayingInfo) -> some View {
    HStack(spacing: 14) {
      skip("backward.fill", Strings.previousTrack) { await store.send(.previous) }
      AccentPlayButton(isPlaying: info.isPlaying, size: 52) { await store.send(.playPause) }
      skip("forward.fill", Strings.nextTrack) { await store.send(.next) }
    }
  }

  private func skip(_ symbol: String, _ label: String, _ action: @escaping () async -> Void)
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
}
