import SwiftUI
import Combine

@MainActor
final class LayoutLabViewModel: ObservableObject {
    @Published var selectedLayout: LayoutType = .radial
    @Published var nodeCount: Int = 10
    @Published var nodes: [GraphNode] = []

    // Wave-specific: phase is driven by SwiftUI animation via WaveLayout.animatableData
    @Published var wavePhase: Double = 0

    init() {
        regenerateNodes()
    }

    func regenerateNodes() {
        nodes = GraphNode.generate(count: nodeCount,
                                   uniformSize: selectedLayout.usesUniformNodes)
    }

    func selectLayout(_ type: LayoutType) {
        guard type != selectedLayout else { return }
        selectedLayout = type
        regenerateNodes()
    }

    func setNodeCount(_ count: Int) {
        nodeCount = count
        regenerateNodes()
    }

    /// Returns an AnyLayout for the current selection.
    /// AnyLayout is a type-erased wrapper that lets SwiftUI animate transitions
    /// between heterogeneous Layout conformers.
    func makeLayout(containerSize: CGSize) -> AnyLayout {
        switch selectedLayout {
        case .radial:
            return AnyLayout(RadialLayout())
        case .spiral:
            return AnyLayout(SpiralLayout())
        case .wave:
            return AnyLayout(WaveLayout(
                amplitude: containerSize.height * 0.26,
                frequency: 2,
                phase: wavePhase
            ))
        case .flow:
            return AnyLayout(FlowLayout(horizontalSpacing: 12, verticalSpacing: 12))
        case .masonry:
            return AnyLayout(MasonryLayout(columns: 3, spacing: 10))
        }
    }
}
