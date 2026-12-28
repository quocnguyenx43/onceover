import SwiftUI

/// The black shape at the top edge: round corners at the bottom, concave shoulders at the top.
/// It draws at the top center of its frame, and the shoulders are outside `width`.
struct NotchShape: Shape {
    static let shoulder: CGFloat = 14
    var width: CGFloat
    var height: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(width, height) }
        set { width = newValue.first; height = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let corner = min(30, 11 + height / 7), shoulder = min(Self.shoulder, max(0, height - corner))
        let left = rect.midX - width / 2, right = rect.midX + width / 2, top = rect.minY, bottom = rect.minY + height
        return Path { path in
            path.move(to: CGPoint(x: left - shoulder, y: top))
            path.addArc(tangent1End: CGPoint(x: left, y: top), tangent2End: CGPoint(x: left, y: bottom), radius: shoulder)
            path.addArc(tangent1End: CGPoint(x: left, y: bottom), tangent2End: CGPoint(x: right, y: bottom), radius: corner)
            path.addArc(tangent1End: CGPoint(x: right, y: bottom), tangent2End: CGPoint(x: right, y: top), radius: corner)
            path.addArc(tangent1End: CGPoint(x: right, y: top), tangent2End: CGPoint(x: right + shoulder, y: top), radius: shoulder)
            path.addLine(to: CGPoint(x: right + shoulder, y: top))
            path.closeSubpath()
        }
    }
}
