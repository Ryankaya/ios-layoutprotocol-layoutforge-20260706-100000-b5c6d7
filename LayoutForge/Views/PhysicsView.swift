import SwiftUI

/// Force-directed graph built with ExternalPositionLayout + LayoutValueKey.
/// TimelineView drives the physics simulation at display refresh rate.
struct PhysicsView: View {
    @StateObject private var vm = PhysicsViewModel()
    @State private var canvasBounds: CGRect = .zero
    @State private var draggedNodeID: UUID? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.06, green: 0.06, blue: 0.12).ignoresSafeArea()

                TimelineView(.animation) { timeline in
                    let _ = updateSimulation(date: timeline.date)

                    ZStack {
                        // Edge canvas drawn below nodes
                        Canvas { ctx, size in
                            drawEdges(ctx: ctx, size: size)
                        }

                        // Nodes positioned by ExternalPositionLayout + LayoutValueKey
                        ExternalPositionLayout {
                            ForEach(vm.nodes) { node in
                                PhysicsNodeView(node: node)
                                    .layoutPosition(node.position)
                                    .gesture(
                                        DragGesture(minimumDistance: 0)
                                            .onChanged { value in
                                                draggedNodeID = node.id
                                                vm.moveNode(id: node.id, to: value.location)
                                            }
                                            .onEnded { _ in
                                                draggedNodeID = nil
                                            }
                                    )
                                    .onTapGesture(count: 2) {
                                        vm.togglePin(id: node.id)
                                    }
                                    .scaleEffect(draggedNodeID == node.id ? 1.2 : 1.0)
                                    .animation(.spring(response: 0.2), value: draggedNodeID)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(
                            GeometryReader { geo in
                                Color.clear.onAppear { canvasBounds = geo.frame(in: .local) }
                                    .onChange(of: geo.size) { _ in canvasBounds = geo.frame(in: .local) }
                            }
                        )
                    }
                }

                // Legend overlay
                VStack {
                    Spacer()
                    legendBar
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                }
            }
            .navigationTitle("Physics Graph")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Simulation tick

    @discardableResult
    private func updateSimulation(date: Date) -> Date {
        vm.update(deltaTime: 0.016, bounds: canvasBounds.isEmpty
                  ? CGRect(x: 0, y: 0, width: 390, height: 600)
                  : canvasBounds)
        return date
    }

    // MARK: - Edge drawing

    private func drawEdges(ctx: GraphicsContext, size: CGSize) {
        for edge in vm.edges {
            guard
                let src = vm.nodes.first(where: { $0.id == edge.sourceID }),
                let dst = vm.nodes.first(where: { $0.id == edge.targetID })
            else { continue }

            let dx = dst.position.x - src.position.x
            let dy = dst.position.y - src.position.y
            let dist = max(sqrt(dx * dx + dy * dy), 1)
            let stretch = abs(dist - edge.restLength) / edge.restLength
            let opacity = 0.2 + min(stretch * 0.5, 0.5)

            var path = Path()
            path.move(to: src.position)
            path.addLine(to: dst.position)

            ctx.stroke(
                path,
                with: .linearGradient(
                    Gradient(colors: [src.color.opacity(opacity), dst.color.opacity(opacity)]),
                    startPoint: src.position,
                    endPoint: dst.position
                ),
                lineWidth: 1.2
            )
        }
    }

    // MARK: - Legend

    private var legendBar: some View {
        HStack(spacing: 16) {
            legendItem(icon: "hand.draw", label: "Drag to move")
            legendItem(icon: "hand.tap.fill", label: "Double-tap to pin")
            Spacer()
            let pinned = vm.nodes.filter { $0.isPinned }.count
            if pinned > 0 {
                Text("\(pinned) pinned")
                    .font(.caption.bold())
                    .foregroundStyle(.yellow)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.systemGray6).opacity(0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private func legendItem(icon: String, label: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.cyan)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
