import SwiftUI

@MainActor
final class PhysicsViewModel: ObservableObject {

    // MARK: - Types

    struct PhysicsNode: Identifiable {
        let id: UUID = UUID()
        var position: CGPoint
        var velocity: CGVector = CGVector(dx: 0, dy: 0)
        var label: String
        var color: Color
        var isPinned: Bool = false
        let radius: CGFloat = 28
    }

    struct PhysicsEdge: Identifiable {
        let id: UUID = UUID()
        let sourceID: UUID
        let targetID: UUID
        let restLength: CGFloat = 120
    }

    // MARK: - State

    @Published var nodes: [PhysicsNode] = []
    @Published var edges: [PhysicsEdge] = []

    // MARK: - Simulation constants

    private let repulsion: CGFloat  = 5500
    private let springK: CGFloat    = 0.025
    private let damping: CGFloat    = 0.87
    private let centerPull: CGFloat = 0.04

    // MARK: - Init

    init() {
        let topics = ["Swift", "Layout", "SwiftUI", "Protocol",
                      "iOS", "Xcode", "Metal", "ARKit",
                      "Vision", "Combine", "Actor", "Async"]
        let colors: [Color] = [.cyan, .purple, .green, .orange,
                               .pink, .yellow, .mint, .indigo,
                               .red, .teal, .blue, .brown]

        // Arrange in a rough circle initially
        let count = topics.count
        nodes = topics.enumerated().map { i, topic in
            let angle = Double(i) / Double(count) * 2 * .pi
            return PhysicsNode(
                position: CGPoint(x: 195 + 130 * cos(angle),
                                  y: 400 + 130 * sin(angle)),
                label: topic,
                color: colors[i % colors.count]
            )
        }

        buildEdges()
    }

    private func buildEdges() {
        edges.removeAll()
        // Ring
        for i in nodes.indices {
            let j = (i + 1) % nodes.count
            edges.append(PhysicsEdge(sourceID: nodes[i].id, targetID: nodes[j].id))
        }
        // Cross links
        let crossPairs = [(0,5),(1,7),(2,9),(3,10),(4,11),(6,8)]
        for (a, b) in crossPairs where a < nodes.count && b < nodes.count {
            edges.append(PhysicsEdge(sourceID: nodes[a].id, targetID: nodes[b].id))
        }
    }

    // MARK: - Simulation update (called by TimelineView)

    func update(deltaTime dt: Double, bounds: CGRect) {
        let cdt = CGFloat(min(dt, 0.033))

        // Coulomb repulsion: O(n²)
        for i in nodes.indices {
            guard !nodes[i].isPinned else { continue }
            var fdx: CGFloat = 0, fdy: CGFloat = 0

            for j in nodes.indices where i != j {
                let dx = nodes[i].position.x - nodes[j].position.x
                let dy = nodes[i].position.y - nodes[j].position.y
                let distSq = max(dx * dx + dy * dy, 64)
                let dist = sqrt(distSq)
                let f = repulsion / distSq
                fdx += (dx / dist) * f
                fdy += (dy / dist) * f
            }
            nodes[i].velocity.dx += fdx * cdt
            nodes[i].velocity.dy += fdy * cdt
        }

        // Hooke spring attraction along edges
        for edge in edges {
            guard
                let iIdx = nodes.firstIndex(where: { $0.id == edge.sourceID }),
                let jIdx = nodes.firstIndex(where: { $0.id == edge.targetID })
            else { continue }

            let dx = nodes[jIdx].position.x - nodes[iIdx].position.x
            let dy = nodes[jIdx].position.y - nodes[iIdx].position.y
            let dist = max(sqrt(dx * dx + dy * dy), 1)
            let displacement = dist - edge.restLength
            let f = springK * displacement
            let fx = (dx / dist) * f
            let fy = (dy / dist) * f

            if !nodes[iIdx].isPinned {
                nodes[iIdx].velocity.dx += fx
                nodes[iIdx].velocity.dy += fy
            }
            if !nodes[jIdx].isPinned {
                nodes[jIdx].velocity.dx -= fx
                nodes[jIdx].velocity.dy -= fy
            }
        }

        // Gravity toward centre of bounds
        let cx = bounds.midX, cy = bounds.midY
        for i in nodes.indices {
            guard !nodes[i].isPinned else { continue }
            nodes[i].velocity.dx += (cx - nodes[i].position.x) * centerPull * cdt
            nodes[i].velocity.dy += (cy - nodes[i].position.y) * centerPull * cdt
        }

        // Integrate, damp, clamp
        for i in nodes.indices {
            guard !nodes[i].isPinned else { continue }
            nodes[i].velocity.dx *= damping
            nodes[i].velocity.dy *= damping
            nodes[i].position.x += nodes[i].velocity.dx
            nodes[i].position.y += nodes[i].velocity.dy

            let pad = nodes[i].radius + 6
            nodes[i].position.x = nodes[i].position.x.clamped(bounds.minX + pad, bounds.maxX - pad)
            nodes[i].position.y = nodes[i].position.y.clamped(bounds.minY + pad, bounds.maxY - pad)
        }
    }

    // MARK: - Interaction

    func togglePin(id: UUID) {
        guard let idx = nodes.firstIndex(where: { $0.id == id }) else { return }
        nodes[idx].isPinned.toggle()
        if nodes[idx].isPinned {
            nodes[idx].velocity = CGVector(dx: 0, dy: 0)
        }
    }

    func moveNode(id: UUID, to position: CGPoint) {
        guard let idx = nodes.firstIndex(where: { $0.id == id }) else { return }
        nodes[idx].position = position
        nodes[idx].velocity = CGVector(dx: 0, dy: 0)
    }
}

// MARK: - CGFloat clamping helper

private extension CGFloat {
    func clamped(_ lo: CGFloat, _ hi: CGFloat) -> CGFloat {
        Swift.min(Swift.max(self, lo), hi)
    }
}
