import NofyCore
import SwiftUI

struct SettingsView: View {
  @Bindable var settings: NofyCore.Settings
  let shelf: ShelfStore
  @StateObject private var login = LoginState()

  var body: some View {
    Form {
      Section(Strings.settingsIsland) {
        Picker(Strings.settingsDisplay, selection: $settings.displayChoice) {
          Text(Strings.displayMain).tag(DisplayChoice.main)
          Text(Strings.displayAll).tag(DisplayChoice.all)
        }
        Picker(Strings.settingsStyle, selection: $settings.islandStyle) {
          Text(Strings.styleFloating).tag(IslandStyle.floating)
          Text(Strings.styleAttached).tag(IslandStyle.attached)
        }
        Picker(Strings.settingsExpand, selection: $settings.expandTrigger) {
          Text(Strings.expandHover).tag(ExpandTrigger.hover)
          Text(Strings.expandClick).tag(ExpandTrigger.click)
        }
        .pickerStyle(.radioGroup)
        LabeledContent(Strings.settingsHoverDelay) {
          HStack {
            Slider(value: hoverDelay, in: 0...1000, step: 50)
              .frame(width: 180)
              .accessibilityLabel(Strings.settingsHoverDelay)
            Text("\(settings.hoverDelayMilliseconds) ms")
              .monospacedDigit()
              .frame(width: 60, alignment: .trailing)
          }
        }
        .disabled(settings.expandTrigger == .click)
      }

      Section(Strings.settingsFeatures) {
        Toggle(Strings.settingsHome, isOn: $settings.homeEnabled)
        Picker(Strings.settingsHomeLeft, selection: homeLeft) {
          ForEach(HomeWidget.allCases) { Text(widgetName($0)).tag($0) }
        }
        .disabled(!settings.homeEnabled)
        Picker(Strings.settingsHomeRight, selection: homeRight) {
          ForEach(HomeWidget.allCases) { Text(widgetName($0)).tag($0) }
        }
        .disabled(!settings.homeEnabled)
        HStack {
          Button(Strings.presetMusicFocus) { settings.apply(.musicAndFocus) }
          Button(Strings.presetShelfClipboard) { settings.apply(.shelfAndClipboard) }
        }
        .disabled(!settings.homeEnabled)
        Toggle(Strings.tabNowPlaying, isOn: $settings.nowPlayingEnabled)
        Toggle(Strings.tabFocus, isOn: $settings.focusEnabled)
        Toggle(Strings.settingsFocusSound, isOn: $settings.focusSoundEnabled)
          .disabled(!settings.focusEnabled)
        Toggle(Strings.tabShelf, isOn: $settings.shelfEnabled)
        Toggle(Strings.tabClipboard, isOn: $settings.clipboardEnabled)
        Toggle(Strings.settingsSaveClipboard, isOn: $settings.saveClipboardHistory)
          .disabled(!settings.clipboardEnabled)
        Text(Strings.settingsSaveClipboardNote)
          .font(.caption)
          .foregroundStyle(.secondary)
      }

      ShelfTraysSection(store: shelf)

      Section(Strings.settingsGeneral) {
        Toggle(Strings.settingsHideFullScreen, isOn: $settings.hideInFullScreen)
        Toggle(Strings.settingsOpenAtLogin, isOn: $settings.openAtLogin)
          .onChange(of: settings.openAtLogin) { _, enabled in applyLogin(enabled) }
        if let loginError = login.error {
          Text(loginError).font(.caption).foregroundStyle(.red)
        }
      }
    }
    .formStyle(.grouped)
    .frame(width: 460)
    .fixedSize(horizontal: false, vertical: true)
    .onAppear {
      if settings.openAtLogin != LoginItem.isEnabled { settings.openAtLogin = LoginItem.isEnabled }
    }
  }

  private var homeLeft: Binding<HomeWidget> {
    Binding(get: { settings.homeLeft }, set: { settings.setHomeLeft($0) })
  }

  private var homeRight: Binding<HomeWidget> {
    Binding(get: { settings.homeRight }, set: { settings.setHomeRight($0) })
  }

  private func widgetName(_ widget: HomeWidget) -> String {
    switch widget {
    case .nowPlaying: Strings.tabNowPlaying
    case .focus: Strings.tabFocus
    case .clipboard: Strings.tabClipboard
    case .shelf: Strings.tabShelf
    }
  }

  private var hoverDelay: Binding<Double> {
    Binding(
      get: { Double(settings.hoverDelayMilliseconds) },
      set: { settings.hoverDelayMilliseconds = Int($0) }
    )
  }

  private func applyLogin(_ enabled: Bool) {
    guard enabled != LoginItem.isEnabled else { return }
    do {
      try LoginItem.set(enabled)
      login.error = nil
    } catch {
      login.error = Strings.settingsLoginFailed(error.localizedDescription)
      settings.openAtLogin = LoginItem.isEnabled
    }
  }
}

@MainActor
final class LoginState: ObservableObject {
  @Published var error: String?
}
