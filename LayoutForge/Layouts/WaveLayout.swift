import SwiftUI

/// Animatable Layout: subviews ride a sine wave.
/// Conforming to Animatable lets SwiftUI interpolate `phase` between animation states,
/// producing a smooth scrolling wave when phase changes inside withAnimation {}.
struct WaveLayout: Layout, Animatable {
    var amplitude: CGFloat
    var frequency: CGFloat   // full cycles across the container width
    var phase: Double        // scroll offset in radians

    var animatableData: Double {
        get { phase }
        set { phase = newValue }
    }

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
        guard subviews.count > 1 else {
            subviews.first?.place(at: CGPoint(x: bounds.midX, y: bounds.midY),
                                  anchor: .center, proposal: .unspecified)
            return
        }

        let step = bounds.width / CGFloat(subviews.count - 1)
        let centerY = bounds.midY

        for (i, subview) in subviews.enumerated() {
            let x = bounds.minX + CGFloat(i) * step
            let t = frequency * (CGFloat(i) / CGFloat(subviews.count - 1)) * 2 * .pi + CGFloat(phase)
            let y = centerY + amplitude * sin(t)
            subview.place(at: CGPoint(x: x, y: y), anchor: .center, proposal: .unspecified)
        }
    }
}
