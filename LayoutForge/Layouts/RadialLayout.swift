import SwiftUI

/// Places subviews evenly around a circle whose radius auto-scales to the container.
struct RadialLayout: Layout {
    var startAngle: Double = -.pi / 2  // 12 o'clock position

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        guard !subviews.isEmpty else { return }
        let radius = min(bounds.width, bounds.height) * 0.38
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let step = (2 * Double.pi) / Double(subviews.count)

        for (i, subview) in subviews.enumerated() {
            let angle = startAngle + step * Double(i)
            let x = center.x + CGFloat(cos(angle)) * radius
            let y = center.y + CGFloat(sin(angle)) * radius
            subview.place(at: CGPoint(x: x, y: y), anchor: .center, proposal: .unspecified)
        }
    }
}
