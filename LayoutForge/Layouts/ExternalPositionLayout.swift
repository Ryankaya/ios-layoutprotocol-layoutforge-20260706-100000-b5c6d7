import SwiftUI

// MARK: - LayoutValueKey

/// LayoutValueKey lets subviews push data up to the containing Layout.
/// Used here to inject externally-computed physics positions into the layout.
enum NodePositionKey: LayoutValueKey {
    static let defaultValue: CGPoint = .zero
}

extension View {
    func layoutPosition(_ point: CGPoint) -> some View {
        layoutValue(key: NodePositionKey.self, value: point)
    }
}

// MARK: - Layout

/// Reads a CGPoint from each subview's NodePositionKey and places the subview there.
/// The simulation in PhysicsViewModel owns the positions; this layout just applies them.
struct ExternalPositionLayout: Layout {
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
        for subview in subviews {
            let pos = subview[NodePositionKey.self]
            subview.place(at: pos, anchor: .center, proposal: .unspecified)
        }
    }
}
