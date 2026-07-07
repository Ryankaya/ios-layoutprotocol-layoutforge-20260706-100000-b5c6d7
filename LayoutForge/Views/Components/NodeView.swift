import SwiftUI

/// A colourful labelled circle used in Lab/Gallery/Physics views.
struct NodeView: View {
    let node: GraphNode

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [node.color.opacity(0.9), node.color.opacity(0.5)],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: node.size
                    )
                )
                .overlay(Circle().stroke(node.color, lineWidth: 1.5))
                .shadow(color: node.color.opacity(0.55), radius: 8, x: 0, y: 0)

            Text(node.label)
                .font(.system(size: node.size * 0.34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: node.size, height: node.size)
    }
}

/// Taller card variant used for Flow and Masonry (so layouts have content to wrap).
struct NodeCard: View {
    let node: GraphNode

    var body: some View {
        VStack(spacing: 4) {
            Circle()
                .fill(node.color.gradient)
                .frame(width: node.size * 0.7, height: node.size * 0.7)

            Text(node.label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)

            Text("Node")
                .font(.system(size: 10))
                .foregroundStyle(node.color.opacity(0.7))
        }
        .frame(width: node.size + 8, height: node.size + 24)
        .background(node.color.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(node.color.opacity(0.3), lineWidth: 1)
        )
    }
}

/// Compact label used in the Physics simulation view.
struct PhysicsNodeView: View {
    let node: PhysicsViewModel.PhysicsNode

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [node.color.opacity(0.85), node.color.opacity(0.4)],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: node.radius * 2
                    )
                )
                .overlay(
                    Circle().stroke(
                        node.isPinned ? Color.white : node.color,
                        lineWidth: node.isPinned ? 2.5 : 1.5
                    )
                )
                .shadow(color: node.color.opacity(0.6), radius: 10)

            Text(node.label.prefix(5))
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .padding(.horizontal, 4)
        }
        .frame(width: node.radius * 2, height: node.radius * 2)
    }
}
