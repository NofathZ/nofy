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
    case .nowPlaying: Strings.tabNowPlaying
    case .clipboard: Strings.tabClipboard
    case .shelf: Strings.tabShelf
    }
  }
}

private struct NowPlayingWidget: View {
  let store: NowPlayingStore

  var body: some View {
    if let info = store.snapshot.info {
      VStack(alignment: .leading, spacing: 8) {
        VStack(alignment: .leading, spacing: 2) {
          Text(info.title).font(.system(size: 13, weight: .semibold)).lineLimit(1)
          Text(info.artist).font(.system(size: 11)).foregroundStyle(Color(white: 0.65)).lineLimit(1)
        }
        HStack(spacing: 18) {
          control("backward.fill", Strings.previousTrack) { await store.send(.previous) }
          control(
            info.isPlaying ? "pause.fill" : "play.fill",
            info.isPlaying ? Strings.pause : Strings.play
          ) {
            await store.send(.playPause)
          }
          control("forward.fill", Strings.nextTrack) { await store.send(.next) }
        }
      }
    } else {
      Text(Strings.nowPlayingNothing).font(.system(size: 12)).foregroundStyle(Color(white: 0.65))
    }
  }

  private func control(_ symbol: String, _ label: String, _ action: @escaping () async -> Void)
    -> some View
  {
    Button {
      Task { await action() }
    } label: {
      Image(systemName: symbol).font(.system(size: 14)).frame(width: 28, height: 28)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(label)
  }
}

private struct WidgetEmpty: View {
  let symbol: String
  let title: String
  let detail: String

  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: symbol)
        .font(.system(size: 17, weight: .medium))
        .foregroundStyle(Color.black)
        .frame(width: 40, height: 40)
        .background(Color.nofyAccent, in: Circle())
      VStack(alignment: .leading, spacing: 2) {
        Text(title).font(.system(size: 14, weight: .semibold))
        Text(detail).font(.system(size: 11)).foregroundStyle(Color(white: 0.65))
      }
    }
  }
}

private struct ClipboardWidget: View {
  let store: ClipboardStore
  @StateObject private var feedback = CopyFeedback()

  var body: some View {
    if let item = store.items.first {
      let copied = feedback.copiedID == item.id
      Button {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(item.text, forType: .string)
        feedback.copiedID = item.id
      } label: {
        VStack(alignment: .leading, spacing: 10) {
          Text(item.text.split(whereSeparator: \.isNewline).first.map(String.init) ?? item.text)
            .font(.system(size: 14, weight: .medium))
            .lineLimit(3)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
          HStack(spacing: 6) {
            Text(Strings.clipboardLatest)
              .font(.system(size: 9, weight: .bold))
              .padding(.horizontal, 6)
              .padding(.vertical, 2)
              .background(Color.nofyAccent, in: Capsule())
              .foregroundStyle(Color.black)
            Image(systemName: copied ? "checkmark.circle.fill" : "doc.on.doc")
              .font(.system(size: 10))
            Text(copied ? Strings.clipboardCopied : Strings.clipboardTapToCopy)
              .font(.system(size: 10))
          }
          .foregroundStyle(copied ? Color.nofyAccent : Color(white: 0.6))
        }
      }
      .buttonStyle(.plain)
      .accessibilityHint(Strings.clipboardCopyHint)
    } else {
      WidgetEmpty(
        symbol: "doc.on.clipboard.fill", title: Strings.homeClipboardNothing,
        detail: Strings.clipboardEmptyDetail)
    }
  }
}

private struct ShelfWidget: View {
  let store: ShelfStore
  private let shown = 4

  var body: some View {
    let items = store.items
    if items.isEmpty {
      WidgetEmpty(
        symbol: "tray.and.arrow.down.fill",
        title: Strings.homeShelfEmpty(store.selectedTray.name),
        detail: Strings.homeShelfDropHint)
    } else {
      VStack(alignment: .leading, spacing: 10) {
        HStack(spacing: 8) {
          ForEach(items.prefix(shown)) { item in
            Image(nsImage: NSWorkspace.shared.icon(forFile: item.url.path))
              .resizable()
              .frame(width: 30, height: 30)
              .frame(width: 48, height: 48)
              .background(
                Color(white: 0.17), in: RoundedRectangle(cornerRadius: 14, style: .continuous)
              )
              .accessibilityLabel(item.name)
          }
          if items.count > shown {
            Text("+\(items.count - shown)")
              .font(.system(size: 13, weight: .bold))
              .foregroundStyle(Color.black)
              .frame(width: 48, height: 48)
              .background(
                Color.nofyAccent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
          }
        }
        Text(Strings.homeShelfSummary(store.selectedTray.name, items.count))
          .font(.system(size: 11))
          .foregroundStyle(Color(white: 0.65))
      }
    }
  }
}
