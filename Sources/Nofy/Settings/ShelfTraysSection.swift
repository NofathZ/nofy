import NofyCore
import SwiftUI

struct ShelfTraysSection: View {
  let store: ShelfStore

  var body: some View {
    Section(Strings.settingsShelfTrays) {
      ForEach(store.trays) { tray in
        HStack {
          TrayNameField(store: store, tray: tray)
          if !tray.isInbox {
            Button(Strings.shelfDeleteTray, role: .destructive) { store.deleteTray(tray.id) }
          }
        }
      }
      Button(Strings.shelfNewTray) { store.createTray() }
        .disabled(store.trays.count >= ShelfLimits.maxTrays)
      Text(Strings.settingsShelfTraysNote(ShelfLimits.maxTrays))
        .font(.caption)
        .foregroundStyle(.secondary)
    }
  }
}

@MainActor
final class TrayNameDraft: ObservableObject {
  @Published var text: String
  init(_ text: String) { self.text = text }
}

struct TrayNameField: View {
  let store: ShelfStore
  let tray: ShelfTray
  @StateObject private var draft: TrayNameDraft

  init(store: ShelfStore, tray: ShelfTray) {
    self.store = store
    self.tray = tray
    _draft = StateObject(wrappedValue: TrayNameDraft(tray.name))
  }

  var body: some View {
    TextField(Strings.settingsTrayName, text: $draft.text)
      .onSubmit {
        if !store.renameTray(tray.id, to: draft.text) { draft.text = tray.name }
      }
      .disabled(tray.isInbox)
      .accessibilityLabel(Strings.settingsTrayName)
  }
}
