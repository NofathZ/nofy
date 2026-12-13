import NofyCore
import SwiftUI

struct IslandView: View {
  let model: IslandModel
  let services: AppServices
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    let expanded = model.isExpanded
    let media = mediaActive
    let size = IslandGeometry.pillSize(expanded: expanded, media: media)
    let radius = IslandGeometry.cornerRadius(expanded: expanded)

    ZStack(alignment: .top) {
      pillShape(radius: radius)
        .fill(Color.black)
      content(expanded: expanded)
    }
    .frame(width: size.width, height: size.height)
    .clipShape(pillShape(radius: radius))
    .contentShape(pillShape(radius: radius))
    .onHover { model.hoverChanged($0) }
    .dropDestination(for: URL.self) { urls, _ in
      guard services.settings.shelfEnabled else { return false }
      let added = services.shelf.add(urls)
      model.show(.shelf)
      return added > 0
    } isTargeted: { targeted in
      if targeted { model.show(.shelf) }
    }
    .onTapGesture { model.clicked() }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .animation(
      reduceMotion ? .easeInOut(duration: 0.15) : .spring(duration: 0.35, bounce: 0.25),
      value: expanded
    )
    .animation(.easeInOut(duration: 0.2), value: media)
    .accessibilityElement(children: .contain)
    .accessibilityLabel(Strings.appName)
  }

  private var mediaActive: Bool {
    let focus = services.focus
    guard !focus.isActive, !focus.justFinished, services.settings.nowPlayingEnabled,
      let info = services.nowPlaying.snapshot.info
    else { return false }
    return info.isPlaying
  }

  private var mediaIdle: some View {
    HStack(spacing: 0) {
      Spacer(minLength: 0)
      EqualizerBars()
    }
    .padding(.horizontal, 12)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  @ViewBuilder
  private var idleLabel: some View {
    let focus = services.focus
    if focus.justFinished {
      Text(Strings.focusDone)
    } else if focus.isActive {
      TimelineView(.periodic(from: .now, by: 0.25)) { context in
        Text(FocusFormat.clock(focus.remaining(at: context.date)))
          .monospacedDigit()
      }
    } else {
      Text("")
    }
  }

  private func pillShape(radius: CGFloat) -> UnevenRoundedRectangle {
    UnevenRoundedRectangle(
      topLeadingRadius: 0,
      bottomLeadingRadius: radius,
      bottomTrailingRadius: radius,
      topTrailingRadius: 0,
      style: .continuous
    )
  }

  @ViewBuilder
  private func content(expanded: Bool) -> some View {
    if expanded {
      ExpandedView(model: model, services: services)
        .transition(.opacity)
    } else if mediaActive {
      Button {
        model.clicked()
      } label: {
        mediaIdle
      }
      .buttonStyle(.plain)
      .accessibilityLabel(Strings.expandIsland)
    } else {
      Button {
        model.clicked()
      } label: {
        idleLabel
          .lineLimit(1)
          .truncationMode(.tail)
          .padding(.horizontal, 12)
          .font(.system(size: 12, weight: .medium))
          .foregroundStyle(Color(white: 0.82))
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .offset(y: -1)
      }
      .buttonStyle(.plain)
      .accessibilityLabel(Strings.expandIsland)
    }
  }
}

struct ExpandedView: View {
  let model: IslandModel
  let services: AppServices

  var body: some View {
    VStack(spacing: 10) {
      tabContent
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      dock
    }
    .padding(.horizontal, 22)
    .padding(.top, 20)
    .padding(.bottom, 13)
    .foregroundStyle(.white)
    .overlay(alignment: .topTrailing) {
      Button {
        model.collapse()
      } label: {
        Image(systemName: "chevron.up")
          .font(.system(size: 11, weight: .semibold))
          .foregroundStyle(Color(white: 0.65))
          .frame(width: 28, height: 28)
      }
      .buttonStyle(.plain)
      .padding(.top, 12)
      .padding(.trailing, 14)
      .accessibilityLabel(Strings.collapseIsland)
    }
  }

  private var dock: some View {
    HStack(spacing: 14) {
      ForEach(services.settings.enabledTabs) { tab in
        let selected = model.visibleTab == tab
        Button {
          model.selectedTab = tab
        } label: {
          VStack(spacing: 3) {
            Image(systemName: symbol(for: tab))
              .font(.system(size: 14, weight: .medium))
              .frame(width: 48, height: 28)
              .background(selected ? Color.white : .clear, in: Capsule())
              .foregroundStyle(selected ? Color.black : Color(white: 0.7))
            Text(title(for: tab))
              .font(.system(size: 11))
              .foregroundStyle(selected ? Color.white : Color(white: 0.65))
          }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title(for: tab))
        .accessibilityAddTraits(selected ? .isSelected : [])
      }
    }
    .frame(maxWidth: .infinity)
  }

  private func symbol(for tab: IslandTab) -> String {
    switch tab {
    case .home: "house"
    case .nowPlaying: "music.note"
    case .focus: "timer"
    case .shelf: "tray.full"
    case .clipboard: "doc.on.clipboard"
    }
  }

  @ViewBuilder
  private var tabContent: some View {
    if model.visibleTab == .home {
      HomeView(model: model, services: services)
    } else if model.visibleTab == .nowPlaying {
      NowPlayingView(store: services.nowPlaying)
    } else if model.visibleTab == .shelf {
      ShelfView(store: services.shelf)
    } else if model.visibleTab == .focus {
      FocusView(timer: services.focus)
    } else if model.visibleTab == .clipboard {
      ClipboardView(store: services.clipboard)
    } else if let tab = model.visibleTab {
      Text("\(title(for: tab)): \(Strings.comingSoon)")
        .font(.system(size: 13))
        .foregroundStyle(Color(white: 0.65))
    } else {
      Text(Strings.noTabsEnabled)
        .font(.system(size: 13))
        .foregroundStyle(Color(white: 0.65))
    }
  }

  private func title(for tab: IslandTab) -> String {
    switch tab {
    case .home: Strings.tabHome
    case .nowPlaying: Strings.tabNowPlaying
    case .focus: Strings.tabFocus
    case .shelf: Strings.tabShelf
    case .clipboard: Strings.tabClipboard
    }
  }
}
