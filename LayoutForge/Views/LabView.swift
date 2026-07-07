import SwiftUI

/// Interactive layout laboratory: switch layouts with animated AnyLayout transitions.
struct LabView: View {
    @StateObject private var vm = LayoutLabViewModel()
    @State private var wavePhase: Double = 0
    @State private var isAnimatingWave: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                layoutPicker
                    .padding(.horizontal)
                    .padding(.top, 8)

                layoutCanvas
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                controlPanel
                    .padding(.horizontal)
                    .padding(.bottom, 8)
            }
            .background(Color(red: 0.06, green: 0.06, blue: 0.12).ignoresSafeArea())
            .navigationTitle("Layout Lab")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            vm.regenerateNodes()
                        }
                    } label: {
                        Image(systemName: "shuffle")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
            }
        }
    }

    // MARK: - Subviews

    private var layoutPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(LayoutType.allCases) { type in
                    Button {
                        withAnimation(.spring(response: 0.55, dampingFraction: 0.75)) {
                            vm.selectLayout(type)
                        }
                        if type == .wave { startWave() }
                        else { stopWave() }
                    } label: {
                        Label(type.title, systemImage: type.icon)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(vm.selectedLayout == type ? .black : type.accent)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(vm.selectedLayout == type ? type.accent : type.accent.opacity(0.15))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var layoutCanvas: some View {
        GeometryReader { geo in
            let layout = vm.makeLayout(containerSize: geo.size)

            ZStack {
                // Grid background
                Canvas { ctx, size in
                    let spacing: CGFloat = 40
                    var path = Path()
                    var x: CGFloat = 0
                    while x <= size.width {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        x += spacing
                    }
                    var y: CGFloat = 0
                    while y <= size.height {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                        y += spacing
                    }
                    ctx.stroke(path, with: .color(.white.opacity(0.04)), lineWidth: 0.5)
                }

                layout {
                    ForEach(vm.nodes) { node in
                        Group {
                            if vm.selectedLayout.usesUniformNodes {
                                NodeView(node: node)
                            } else {
                                NodeCard(node: node)
                            }
                        }
                        .transition(.scale.combined(with: .opacity))
                        .id(node.id)
                    }
                }
                .animation(.spring(response: 0.5, dampingFraction: 0.72), value: vm.nodes)
            }
        }
    }

    private var controlPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: vm.selectedLayout.icon)
                    .foregroundStyle(vm.selectedLayout.accent)
                Text(vm.selectedLayout.apiName)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundStyle(vm.selectedLayout.accent)
                Spacer()
                if vm.selectedLayout == .wave {
                    Button(isAnimatingWave ? "Pause Wave" : "Animate Wave") {
                        isAnimatingWave ? stopWave() : startWave()
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.green)
                }
            }

            Text(vm.selectedLayout.description)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Divider().opacity(0.3)

            HStack {
                Text("Nodes: \(vm.nodeCount)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Stepper("", value: Binding(
                    get: { vm.nodeCount },
                    set: { vm.setNodeCount(max(3, min(24, $0))) }
                ), in: 3...24)
                .labelsHidden()
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.systemGray6).opacity(0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - Wave animation

    private func startWave() {
        guard !isAnimatingWave else { return }
        isAnimatingWave = true
        wavePhase = 0
        withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
            wavePhase = 2 * .pi
            vm.wavePhase = 2 * .pi
        }
    }

    private func stopWave() {
        isAnimatingWave = false
        // Animation is tied to the state variable; SwiftUI stops when we remove withAnimation context
    }
}
