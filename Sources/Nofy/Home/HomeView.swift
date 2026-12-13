import AppKit
import NofyCore
import SwiftUI

struct HomeView: View {
  let model: IslandModel
  let services: AppServices

  var body: some View {
    HStack(spacing: 10) {
      card(services.settings.homeLeft)
      card(services.settings.homeRight)
    }
  }

  private func card(_ widget: HomeWidget) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      Button {
        model.show(widget.tab)
      } label: {
        Text(title(widget))
          .font(.system(size: 11))
          .foregroundStyle(Color(white: 0.65))
      }
      .buttonStyle(.plain)
      .accessibilityLabel(Strings.homeOpenPage(title(widget)))
      if services.settings.isAvailable(widget) {
        content(widget)
      } else {
        Text(Strings.homeWidgetOff)
          .font(.system(size: 12))
          .foregroundStyle(Color(white: 0.65))
      }
      Spacer(minLength: 0)
    }
    .padding(16)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(Color(white: 0.11), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
  }

  @ViewBuilder
  private func content(_ widget: HomeWidget) -> some View {
    switch widget {
    case .nowPlaying: NowPlayingWidget(store: services.nowPlaying)
    case .clipboard: ClipboardWidget(store: services.clipboard)
    case .shelf: ShelfWidget(store: services.shelf)
    }
  }

  private func title(_ widget: HomeWidget) -> String {
    switch widget {
    case .nowPlaying: Strings.widgetMusic
    case .clipboard: Strings.tabClipboard
    case .shelf: Strings.tabShelf
    }
  }
}

private struct NowPlayingWidget: View {
  let store: NowPlayingStore

  var body: some View {
    if let info = store.snapshot.info {
      VStack(alignment: .leading, spacing: 12) {
        HStack(spacing: 12) {
          TrackArtwork(data: store.artwork, source: info.source, size: 64)
          VStack(alignment: .leading, spacing: 2) {
            Text(info.title).font(.system(size: 16, weight: .bold)).lineLimit(1)
            Text(info.artist).font(.system(size: 12)).foregroundStyle(Color(white: 0.65))
              .lineLimit(1)
          }
          Spacer(minLength: 0)
          AccentPlayButton(isPlaying: info.isPlaying, size: 42) { await store.send(.playPause) }
        }
        PlaybackWaveform(info: info, barCount: 44, height: 22)
      }
    } else {
      Text(Strings.nowPlayingNothing).font(.system(size: 12)).foregroundStyle(Color(white: 0.65))
    }
  }
}

private struct ClipboardWidget: View {
  let store: ClipboardStore

  var body: some View {
    if let item = store.items.first {
      Button {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(item.text, forType: .string)
      } label: {
        Text(item.text.split(whereSeparator: \.isNewline).first.map(String.init) ?? item.text)
          .font(.system(size: 12))
          .lineLimit(3)
          .multilineTextAlignment(.leading)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      .buttonStyle(.plain)
      .accessibilityHint(Strings.clipboardCopyHint)
    } else {
      Text(Strings.clipboardEmpty).font(.system(size: 12)).foregroundStyle(Color(white: 0.65))
    }
  }
}

private struct ShelfWidget: View {
  let store: ShelfStore

  var body: some View {
    let items = store.items
    VStack(alignment: .leading, spacing: 6) {
      Text(Strings.homeShelfSummary(store.selectedTray.name, items.count)).font(.system(size: 12))
      HStack(spacing: 6) {
        ForEach(items.prefix(4)) { item in
          Image(nsImage: NSWorkspace.shared.icon(forFile: item.url.path))
            .resizable()
            .frame(width: 28, height: 28)
            .accessibilityLabel(item.name)
        }
      }
    }
  }
}
