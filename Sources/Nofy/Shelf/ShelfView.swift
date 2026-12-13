import AppKit
import NofyCore
import SwiftUI

struct ShelfView: View {
  let store: ShelfStore

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      trayBar
      content
    }
  }

  private var trayBar: some View {
    HStack(spacing: 8) {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 6) {
          ForEach(store.trays) { tray in
            let selected = tray.id == store.selectedTrayID
            Button(tray.name) { store.selectedTrayID = tray.id }
              .buttonStyle(.plain)
              .font(.system(size: 12, weight: selected ? .semibold : .regular))
              .padding(.horizontal, 12)
              .padding(.vertical, 5)
              .background(selected ? Color.nofyAccent : Color(white: 0.14), in: Capsule())
              .foregroundStyle(selected ? Color.black : Color(white: 0.75))
              .accessibilityAddTraits(selected ? .isSelected : [])
              .contextMenu {
                Button(Strings.shelfClearUnpinned) { store.clearUnpinned(in: tray.id) }
                if !tray.isInbox {
                  Button(Strings.shelfDeleteTray) { store.deleteTray(tray.id) }
                }
              }
          }
          if store.trays.count < ShelfLimits.maxTrays {
            Button {
              store.createTray()
            } label: {
              Image(systemName: "plus").font(.system(size: 11, weight: .semibold))
                .frame(width: 26, height: 26)
                .background(Color(white: 0.14), in: Circle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color(white: 0.75))
            .accessibilityLabel(Strings.shelfNewTray)
          }
        }
      }
      if !store.items.isEmpty {
        Text(Strings.shelfCount(store.items.count))
          .font(.system(size: 11))
          .foregroundStyle(Color(white: 0.6))
        Button {
          store.clearUnpinned()
        } label: {
          Image(systemName: "trash").font(.system(size: 11))
            .frame(width: 26, height: 26)
            .background(Color(white: 0.14), in: Circle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(white: 0.75))
        .accessibilityLabel(Strings.shelfClearUnpinned)
      }
    }
  }

  @ViewBuilder
  private var content: some View {
    if store.items.isEmpty {
      EmptyState(
        symbol: "tray.and.arrow.down.fill",
        title: Strings.shelfDropHere(store.selectedTray.name),
        detail: Strings.shelfDragOut)
    } else {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 10) {
          ForEach(store.items) { item in
            card(item)
          }
        }
        .padding(.vertical, 2)
      }
    }
  }

  private func card(_ item: ShelfItem) -> some View {
    VStack(spacing: 8) {
      Image(nsImage: NSWorkspace.shared.icon(forFile: item.url.path))
        .resizable()
        .frame(width: 48, height: 48)
      Text(item.name)
        .font(.system(size: 11, weight: .medium))
        .lineLimit(2)
        .multilineTextAlignment(.center)
        .truncationMode(.middle)
        .frame(width: 84, height: 28, alignment: .top)
    }
    .padding(.horizontal, 10)
    .padding(.vertical, 12)
    .background(Color(white: 0.12), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .strokeBorder(item.isPinned ? Color.nofyAccent : .clear, lineWidth: 1.5)
    )
    .overlay(alignment: .topTrailing) {
      Button {
        store.remove(item)
      } label: {
        Image(systemName: "xmark.circle.fill").foregroundStyle(Color(white: 0.5))
      }
      .buttonStyle(.plain)
      .padding(6)
      .accessibilityLabel(Strings.shelfRemove(item.name))
    }
    .overlay(alignment: .topLeading) {
      Button {
        store.togglePin(item)
      } label: {
        Image(systemName: item.isPinned ? "pin.fill" : "pin")
          .font(.system(size: 11))
          .foregroundStyle(item.isPinned ? Color.nofyAccent : Color(white: 0.5))
      }
      .buttonStyle(.plain)
      .padding(8)
      .accessibilityLabel(
        item.isPinned ? Strings.shelfUnpin(item.name) : Strings.shelfPin(item.name))
    }
    .contentShape(Rectangle())
    .onTapGesture { NSWorkspace.shared.open(item.url) }
    .draggable(item.url)
    .accessibilityElement(children: .contain)
    .accessibilityLabel(item.name)
    .accessibilityHint(Strings.shelfOpenHint)
  }
}
