import NofyCore
import SwiftUI

struct IslandView: View {
  let model: IslandModel
  let services: AppServices
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    let style = services.settings.islandStyle
    let expanded = model.isExpanded
    let size = IslandGeometry.pillSize(expanded: expanded, style: style)
    let radius = IslandGeometry.cornerRadius(expanded: expanded, style: style)

    ZStack(alignment: .top) {
      pillShape(style: style, radius: radius)
        .fill(Color.black)
        .shadow(color: .black.opacity(style == .floating ? 0.45 : 0), radius: 10, y: 4)
      content(expanded: expanded)
    }
    .frame(width: size.width, height: size.height)
    .clipShape(pillShape(style: style, radius: radius))
    .contentShape(pillShape(style: style, radius: radius))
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
    .padding(.top, IslandMetrics.topGap(for: style))
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .animation(
      reduceMotion ? .easeInOut(duration: 0.15) : .spring(duration: 0.35, bounce: 0.25),
      value: expanded
    )
    .animation(.easeInOut(duration: 0.2), value: style)
    .accessibilityElement(children: .contain)
    .accessibilityLabel(Strings.appName)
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
    } else if services.settings.nowPlayingEnabled, let info = services.nowPlaying.snapshot.info,
      info.isPlaying
    {
      Text(info.title)
    } else {
      Text("")
    }
  }

  private func pillShape(style: IslandStyle, radius: CGFloat) -> AnyShape {
    switch style {
    case .floating:
      AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    case .attached:
      AnyShape(
        UnevenRoundedRectangle(
          topLeadingRadius: 0,
          bottomLeadingRadius: radius,
          bottomTrailingRadius: radius,
          topTrailingRadius: 0,
          style: .continuous
        ))
    }
  }

  @ViewBuilder
  private func content(expanded: Bool) -> some View {
    if expanded {
      ExpandedView(model: model, services: services)
        .transition(.opacity)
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
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        tabBar
        Spacer()
        Button(Strings.collapse) { model.collapse() }
          .buttonStyle(.plain)
          .font(.system(size: 12))
          .foregroundStyle(Color(white: 0.65))
          .accessibilityLabel(Strings.collapseIsland)
      }
      tabContent
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .padding(.horizontal, 20)
    .padding(.top, 16)
    .padding(.bottom, 16)
    .foregroundStyle(.white)
  }

  private var tabBar: some View {
    HStack(spacing: 6) {
      ForEach(services.settings.enabledTabs) { tab in
        let selected = model.visibleTab == tab
        Button(title(for: tab)) { model.selectedTab = tab }
          .buttonStyle(.plain)
          .font(.system(size: 12))
          .padding(.horizontal, 12)
          .padding(.vertical, 6)
          .background(selected ? Color(white: 0.17) : .clear, in: Capsule())
          .foregroundStyle(selected ? Color.white : Color(white: 0.65))
          .accessibilityAddTraits(selected ? .isSelected : [])
      }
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
