import AppKit
import NofyCore
import SwiftUI

struct ClipboardView: View {
  let store: ClipboardStore
  @StateObject private var feedback = CopyFeedback()

  var body: some View {
    if store.items.isEmpty {
      EmptyState(
        symbol: "doc.on.clipboard.fill", title: Strings.clipboardEmpty,
        detail: Strings.clipboardEmptyDetail)
    } else {
      VStack(spacing: 8) {
        HStack {
          Text(Strings.clipboardCount(store.items.count))
            .font(.system(size: 11))
            .foregroundStyle(Color(white: 0.6))
          Spacer()
          Button(Strings.clipboardClear) { store.clear() }
            .buttonStyle(.plain)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(Color(white: 0.14), in: Capsule())
            .foregroundStyle(Color(white: 0.75))
        }
        ScrollView(.vertical, showsIndicators: false) {
          LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)],
            spacing: 8
          ) {
            ForEach(store.items) { item in
              card(item, latest: item.id == store.items.first?.id)
            }
          }
        }
      }
    }
  }

  private func card(_ item: ClipboardItem, latest: Bool) -> some View {
    let copied = feedback.copiedID == item.id
    return Button {
      NSPasteboard.general.clearContents()
      NSPasteboard.general.setString(item.text, forType: .string)
      feedback.copiedID = item.id
    } label: {
      VStack(alignment: .leading, spacing: 8) {
        Text(preview(item.text))
          .font(.system(size: 12))
          .lineLimit(2)
          .multilineTextAlignment(.leading)
          .frame(maxWidth: .infinity, minHeight: 32, alignment: .topLeading)
        HStack(spacing: 6) {
          Image(systemName: copied ? "checkmark.circle.fill" : "doc.on.doc")
            .font(.system(size: 10))
          Text(copied ? Strings.clipboardCopied : relative(item.copiedAt))
            .font(.system(size: 10))
          Spacer()
          if latest {
            Text(Strings.clipboardLatest)
              .font(.system(size: 9, weight: .bold))
              .padding(.horizontal, 6)
              .padding(.vertical, 2)
              .background(Color.nofyAccent, in: Capsule())
              .foregroundStyle(Color.black)
          }
        }
        .foregroundStyle(copied ? Color.nofyAccent : Color(white: 0.6))
      }
      .padding(12)
      .background(Color(white: 0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: 16, style: .continuous)
          .strokeBorder(copied ? Color.nofyAccent : .clear, lineWidth: 1.5)
      )
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(preview(item.text))
    .accessibilityHint(Strings.clipboardCopyHint)
  }

  private func preview(_ text: String) -> String {
    text.split(whereSeparator: \.isNewline).first.map(String.init) ?? text
  }

  private func relative(_ date: Date) -> String {
    let seconds = Date().timeIntervalSince(date)
    if seconds < 60 { return Strings.clipboardNow }
    return RelativeDateTimeFormatter.short.localizedString(for: date, relativeTo: Date())
  }
}

extension RelativeDateTimeFormatter {
  @MainActor static let short: RelativeDateTimeFormatter = {
    let formatter = RelativeDateTimeFormatter()
    formatter.unitsStyle = .abbreviated
    return formatter
  }()
}

@MainActor
final class CopyFeedback: ObservableObject {
  @Published var copiedID: UUID?
}
