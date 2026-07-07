import SwiftUI

struct GraphNode: Identifiable, Hashable {
    let id: UUID
    var label: String
    var color: Color
    var size: CGFloat

    init(label: String, color: Color, size: CGFloat = 44) {
        self.id = UUID()
        self.label = label
        self.color = color
        self.size = size
    }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: GraphNode, rhs: GraphNode) -> Bool { lhs.id == rhs.id }
}

extension GraphNode {
    static let palette: [Color] = [
        .red, .orange, .yellow, .green, .mint, .teal,
        .cyan, .blue, .indigo, .purple, .pink
    ]

    static func generate(count: Int, uniformSize: Bool = false) -> [GraphNode] {
        let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ").map(String.init)
        return (0..<count).map { i in
            let size: CGFloat = uniformSize ? 48 : CGFloat.random(in: 36...64)
            return GraphNode(
                label: letters[i % letters.count],
                color: palette[i % palette.count],
                size: size
            )
        }
    }
}
