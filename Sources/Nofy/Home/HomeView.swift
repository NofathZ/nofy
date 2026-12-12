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
    .padding(12)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(Color(white: 0.11), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
  }

  @ViewBuilder
  private func content(_ widget: HomeWidget) -> some View {
    switch widget {
    case .nowPlaying: NowPlayingWidget(store: services.nowPlaying)
    case .focus: FocusWidget(timer: services.focus)
    case .clipboard: ClipboardWidget(store: services.clipboard)
    case .shelf: ShelfWidget(store: services.shelf)
    }
  }

  private func title(_ widget: HomeWidget) -> String {
    switch widget {
    case .nowPlaying: Strings.tabNowPlaying
    case .focus: Strings.tabFocus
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

private struct FocusWidget: View {
  let timer: FocusTimer

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      TimelineView(.periodic(from: .now, by: 0.25)) { context in
        Text(
          timer.justFinished
            ? Strings.focusDone : FocusFormat.clock(timer.remaining(at: context.date))
        )
        .font(.system(size: 30, weight: .semibold).monospacedDigit())
      }
      HStack(spacing: 8) {
        Button(primaryTitle) { if timer.isRunning { timer.pause() } else { timer.start() } }
          .buttonStyle(.plain)
          .font(.system(size: 12, weight: .semibold))
          .padding(.horizontal, 14)
          .padding(.vertical, 4)
          .background(Color.white, in: Capsule())
          .foregroundStyle(Color.black)
        if timer.isActive || timer.state == .finished {
          Button(Strings.focusReset) { timer.reset() }
            .buttonStyle(.plain)
            .font(.system(size: 12))
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(Color(white: 0.2), in: Capsule())
        }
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
