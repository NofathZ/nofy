import AppKit
import NofyCore
import SwiftUI

@MainActor
final class IslandController {
  private struct Entry {
    let panel: IslandPanel
    let model: IslandModel
  }

  private let services: AppServices
  private var settings: NofyCore.Settings { services.settings }
  private var entries: [Entry] = []

  init(services: AppServices) {
    self.services = services
    NotificationCenter.default.addObserver(
      forName: NSApplication.didChangeScreenParametersNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      MainActor.assumeIsolated { self?.rebuild() }
    }
    rebuild()
    observeSettings()
  }

  func showIsland() {
    entries.first?.model.expand()
  }

  func show(_ tab: IslandTab) {
    entries.first?.model.show(tab)
  }

  private func observeSettings() {
    withObservationTracking {
      _ = settings.islandStyle
      _ = settings.displayChoice
      _ = settings.hideInFullScreen
    } onChange: { [weak self] in
      Task { @MainActor in
        self?.rebuild()
        self?.observeSettings()
      }
    }
  }

  private func rebuild() {
    for entry in entries { entry.panel.close() }
    entries = []

    let screens = NSScreen.screens
    let main = NSScreen.screens.first
    let infos = screens.map {
      ScreenInfo(hasNotch: $0.safeAreaInsets.top > 0, isMain: $0 == main)
    }
    for index in DisplayTargeting.targets(screens: infos, choice: settings.displayChoice) {
      let frame = IslandGeometry.panelFrame(
        screenFrame: screens[index].frame, style: settings.islandStyle)
      let panel = IslandPanel(frame: frame, hideInFullScreen: settings.hideInFullScreen)
      let model = IslandModel(settings: settings)
      let host = NSHostingView(
        rootView: IslandView(model: model, services: services))
      host.sizingOptions = []
      panel.contentView = host
      panel.setFrame(frame, display: true)
      panel.orderFrontRegardless()
      entries.append(Entry(panel: panel, model: model))
    }
  }
}
