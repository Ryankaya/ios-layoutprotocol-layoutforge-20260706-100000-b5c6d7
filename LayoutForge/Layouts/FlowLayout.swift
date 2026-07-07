import SwiftUI

/// Word-wrap flow layout: fills a row left-to-right, breaks when the next item overflows.
/// Uses Layout's Cache type to avoid recomputing positions on every render pass.
struct FlowLayout: Layout {
    var horizontalSpacing: CGFloat = 10
    var verticalSpacing: CGFloat = 10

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
        let maxWidth = proposal.width ?? 390
        let result = computeLayout(subviews: subviews, maxWidth: maxWidth)
        cache = result
        return CGSize(width: maxWidth, height: result.totalHeight)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout Cache
    ) {
        // Recompute if stale (e.g. bounds changed)
        if cache.positions.count != subviews.count {
            cache = computeLayout(subviews: subviews, maxWidth: bounds.width)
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

    private func computeLayout(subviews: Subviews, maxWidth: CGFloat) -> Cache {
        var positions: [CGPoint] = []
        var sizes: [CGSize] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + verticalSpacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            sizes.append(size)
            x += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
        }

        return Cache(positions: positions, sizes: sizes, totalHeight: y + rowHeight)
    }
}
