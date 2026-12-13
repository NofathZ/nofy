import Observation

@MainActor
@Observable
public final class IslandModel {
  public private(set) var isExpanded = false
  public var selectedTab: IslandTab

  @ObservationIgnored private let settings: Settings
  @ObservationIgnored private var pending: Task<Void, Never>?

  public init(settings: Settings) {
    self.settings = settings
    selectedTab = settings.enabledTabs.first ?? .nowPlaying
  }

  public var visibleTab: IslandTab? {
    let tabs = settings.enabledTabs
    return tabs.contains(selectedTab) ? selectedTab : tabs.first
  }

  public func hoverChanged(_ inside: Bool) {
    pending?.cancel()
    if inside {
      guard settings.expandTrigger == .hover, !isExpanded else { return }
      let delay = Duration.milliseconds(settings.hoverDelayMilliseconds)
      pending = Task { [weak self] in
        try? await Task.sleep(for: delay)
        guard !Task.isCancelled else { return }
        self?.isExpanded = true
      }
    } else {
      guard isExpanded else { return }
      pending = Task { [weak self] in
        try? await Task.sleep(for: IslandMetrics.collapseDelay)
        guard !Task.isCancelled else { return }
        self?.isExpanded = false
      }
    }
  }

  public func clicked() {
    pending?.cancel()
    if !isExpanded { isExpanded = true }
  }

  public func expand() {
    pending?.cancel()
    isExpanded = true
  }

  public func show(_ tab: IslandTab) {
    guard settings.isEnabled(tab) else { return }
    selectedTab = tab
    expand()
  }

  public func collapse() {
    pending?.cancel()
    isExpanded = false
  }
}
