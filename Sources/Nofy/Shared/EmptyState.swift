import SwiftUI

struct EmptyState: View {
  let symbol: String
  let title: String
  var detail: String?

  var body: some View {
    VStack(spacing: 10) {
      Image(systemName: symbol)
        .font(.system(size: 22, weight: .medium))
        .foregroundStyle(Color.black)
        .frame(width: 52, height: 52)
        .background(Color.nofyAccent, in: Circle())
      Text(title).font(.system(size: 14, weight: .semibold))
      if let detail {
        Text(detail).font(.system(size: 11)).foregroundStyle(Color(white: 0.65))
      }
    }
    .multilineTextAlignment(.center)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .overlay(
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .strokeBorder(Color(white: 0.28), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
    )
  }
}
