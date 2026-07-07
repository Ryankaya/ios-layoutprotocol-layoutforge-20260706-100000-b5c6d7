import SwiftUI

/// Pinterest-style staggered grid: each new item is placed in the shortest column.
/// Demonstrates Cache with computed column heights to avoid repeated sizing work.
struct MasonryLayout: Layout {
    var columns: Int = 3
    var spacing: CGFloat = 10

    struct Cache {
        var positions: [CGPoint] = []
        var sizes: [CGSize] = []
        var totalHeight: CGFloat = 0
    }

    func makeCache(subviews: Subviews) -> Cache { Cache() }

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Cache
    ) -> CGSize {
        let width = proposal.width ?? 390
        let result = computeLayout(subviews: subviews, containerWidth: width)
        cache = result
        return CGSize(width: width, height: result.totalHeight)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Cache
    ) {
        if cache.positions.count != subviews.count {
            cache = computeLayout(subviews: subviews, containerWidth: bounds.width)
        }

        for (i, subview) in subviews.enumerated() {
            guard i < cache.positions.count else { continue }
            let pos = CGPoint(
                x: bounds.minX + cache.positions[i].x,
                y: bounds.minY + cache.positions[i].y
            )
            subview.place(at: pos, anchor: .topLeading,
                          proposal: ProposedViewSize(cache.sizes[i]))
        }
    }

    // MARK: - Private

    private func computeLayout(subviews: Subviews, containerWidth: CGFloat) -> Cache {
        let cols = max(1, columns)
        let colWidth = (containerWidth - spacing * CGFloat(cols - 1)) / CGFloat(cols)
        var colHeights = Array(repeating: CGFloat(0), count: cols)
        var positions: [CGPoint] = []
        var sizes: [CGSize] = []

        for subview in subviews {
            let proposedSize = ProposedViewSize(width: colWidth, height: nil)
            let size = subview.sizeThatFits(proposedSize)
            let adjustedSize = CGSize(width: colWidth, height: max(size.height, 40))

            // Place in the shortest column
            let shortest = colHeights.enumerated().min(by: { $0.element < $1.element })!
            let x = CGFloat(shortest.offset) * (colWidth + spacing)
            let y = shortest.element
            positions.append(CGPoint(x: x, y: y))
            sizes.append(adjustedSize)
            colHeights[shortest.offset] += adjustedSize.height + spacing
        }

        return Cache(
            positions: positions,
            sizes: sizes,
            totalHeight: colHeights.max() ?? 0
        )
    }
}
