import AppKit
import NofyCore
import SwiftUI

struct ClipboardView: View {
  let store: ClipboardStore
  @StateObject private var feedback = CopyFeedback()

  var body: some View {
    if store.items.isEmpty {
      Text(Strings.clipboardEmpty)
        .font(.system(size: 13))
        .foregroundStyle(Color(white: 0.65))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    } else {
      VStack(spacing: 6) {
        ScrollView(.vertical, showsIndicators: false) {
          VStack(spacing: 6) {
            ForEach(store.items) { item in
              row(item)
            }
          }
        }
        HStack {
          Spacer()
          Button(Strings.clipboardClear) { store.clear() }
            .buttonStyle(.plain)
            .font(.system(size: 11))
            .foregroundStyle(Color(white: 0.65))
        }
      }
    }
  }

  private func row(_ item: ClipboardItem) -> some View {
    Button {
      NSPasteboard.general.clearContents()
      NSPasteboard.general.setString(item.text, forType: .string)
      feedback.copiedID = item.id
    } label: {
      HStack {
        Text(preview(item.text)).lineLimit(1).truncationMode(.tail)
        Spacer(minLength: 8)
        Text(feedback.copiedID == item.id ? Strings.clipboardCopied : relative(item.copiedAt))
          .foregroundStyle(Color(white: 0.65))
      }
      .font(.system(size: 12))
      .padding(.horizontal, 12)
      .padding(.vertical, 8)
      .background(Color(white: 0.11), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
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
