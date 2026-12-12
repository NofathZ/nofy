import AppKit
import NofyCore
import SwiftUI

struct ShelfView: View {
  let store: ShelfStore

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      trayBar
      content
    }
  }

  private var trayBar: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 6) {
        ForEach(store.trays) { tray in
          let selected = tray.id == store.selectedTrayID
          Button(tray.name) { store.selectedTrayID = tray.id }
            .buttonStyle(.plain)
            .font(.system(size: 11))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(selected ? Color(white: 0.2) : .clear, in: Capsule())
            .foregroundStyle(selected ? Color.white : Color(white: 0.65))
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
            Image(systemName: "plus").font(.system(size: 10, weight: .semibold))
              .frame(width: 22, height: 22)
          }
          .buttonStyle(.plain)
          .foregroundStyle(Color(white: 0.65))
          .accessibilityLabel(Strings.shelfNewTray)
        }
      }
    }
  }

  @ViewBuilder
  private var content: some View {
    if store.items.isEmpty {
      VStack(spacing: 4) {
        Text(Strings.shelfDropHere(store.selectedTray.name)).font(.system(size: 13))
        Text(Strings.shelfDragOut).font(.system(size: 11)).foregroundStyle(Color(white: 0.65))
      }
      .foregroundStyle(Color(white: 0.82))
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .overlay(
        RoundedRectangle(cornerRadius: 12, style: .continuous)
          .strokeBorder(Color(white: 0.4), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
      )
    } else {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 10) {
          ForEach(store.items) { item in
            chip(item)
          }
        }
        .padding(.vertical, 2)
      }
    }
  }

  private func chip(_ item: ShelfItem) -> some View {
    VStack(spacing: 6) {
      Image(nsImage: NSWorkspace.shared.icon(forFile: item.url.path))
        .resizable()
        .frame(width: 40, height: 40)
      Text(item.name)
        .font(.system(size: 11))
        .lineLimit(1)
        .truncationMode(.middle)
        .frame(width: 76)
    }
    .padding(8)
    .background(Color(white: 0.11), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    .overlay(alignment: .topTrailing) {
      Button {
        store.remove(item)
      } label: {
        Image(systemName: "xmark.circle.fill").foregroundStyle(Color(white: 0.6))
      }
      .buttonStyle(.plain)
      .padding(2)
      .accessibilityLabel(Strings.shelfRemove(item.name))
    }
    .overlay(alignment: .topLeading) {
      Button {
        store.togglePin(item)
      } label: {
        Image(systemName: item.isPinned ? "pin.fill" : "pin")
          .font(.system(size: 10))
          .foregroundStyle(item.isPinned ? Color.yellow : Color(white: 0.6))
      }
      .buttonStyle(.plain)
      .padding(4)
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
