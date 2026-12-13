import SwiftUI

struct NotchShape: Shape {
  var ear: CGFloat
  var bottomRadius: CGFloat

  var animatableData: CGFloat {
    get { bottomRadius }
    set { bottomRadius = newValue }
  }

  func path(in rect: CGRect) -> Path {
    let k: CGFloat = 0.5523
    let e = ear
    let r = min(bottomRadius, (rect.height - e) > 0 ? rect.height - e : 0, (rect.width - 2 * e) / 2)
    let w = rect.width
    let h = rect.height
    var p = Path()
    p.move(to: CGPoint(x: 0, y: 0))
    p.addLine(to: CGPoint(x: w, y: 0))
    p.addCurve(
      to: CGPoint(x: w - e, y: e),
      control1: CGPoint(x: w - k * e, y: 0),
      control2: CGPoint(x: w - e, y: e - k * e))
    p.addLine(to: CGPoint(x: w - e, y: h - r))
    p.addCurve(
      to: CGPoint(x: w - e - r, y: h),
      control1: CGPoint(x: w - e, y: h - r + k * r),
      control2: CGPoint(x: w - e - r + k * r, y: h))
    p.addLine(to: CGPoint(x: e + r, y: h))
    p.addCurve(
      to: CGPoint(x: e, y: h - r),
      control1: CGPoint(x: e + r - k * r, y: h),
      control2: CGPoint(x: e, y: h - r + k * r))
    p.addLine(to: CGPoint(x: e, y: e))
    p.addCurve(
      to: CGPoint(x: 0, y: 0),
      control1: CGPoint(x: e, y: e - k * e),
      control2: CGPoint(x: k * e, y: 0))
    p.closeSubpath()
    return p
  }
}
