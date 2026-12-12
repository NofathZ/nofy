import AppKit
import NofyCore
import SwiftUI

struct ShelfView: View {
  let store: ShelfStore

  var body: some View {
    if store.items.isEmpty {
      VStack(spacing: 4) {
        Text(Strings.shelfDropHere).font(.system(size: 13))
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
    .contentShape(Rectangle())
    .onTapGesture { NSWorkspace.shared.open(item.url) }
    .draggable(item.url)
    .accessibilityElement(children: .combine)
    .accessibilityLabel(item.name)
    .accessibilityHint(Strings.shelfOpenHint)
    .accessibilityAddTraits(.isButton)
  }
}
