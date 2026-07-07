import SwiftUI

/// Positions subviews along an Archimedes spiral: r = a + b·θ, clamped to container.
struct SpiralLayout: Layout {
    /// Pixels added to the radius per full revolution.
    var coilSpacing: CGFloat = 32
    /// Angular step per subview in radians (controls spiral tightness).
    var angularStep: Double = 0.6

    private var radiusPerRadian: CGFloat { coilSpacing / (2 * .pi) }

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
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let maxRadius = min(bounds.width, bounds.height) * 0.46

        for (i, subview) in subviews.enumerated() {
            let theta = angularStep * Double(i)
            // a = initial offset so index 0 is not on the centre point
            let r = min(16 + radiusPerRadian * CGFloat(theta), maxRadius)
            let x = center.x + CGFloat(cos(theta)) * r
            let y = center.y + CGFloat(sin(theta)) * r
            subview.place(at: CGPoint(x: x, y: y), anchor: .center, proposal: .unspecified)
        }
    }
}
