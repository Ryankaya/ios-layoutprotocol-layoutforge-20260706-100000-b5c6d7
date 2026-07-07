import SwiftUI

/// A card in the Gallery that displays a mini live preview of one layout type.
struct LayoutCard: View {
    let type: LayoutType
    let isSelected: Bool
    var onTap: () -> Void = {}

    @State private var wavePhase: Double = 0

    private let previewNodes: [GraphNode] = GraphNode.generate(count: 8, uniformSize: true)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Mini preview
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(.systemGray6).opacity(0.18))

                miniPreview
                    .padding(12)
            }
            .frame(height: 130)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? type.accent : Color.white.opacity(0.08), lineWidth: isSelected ? 2 : 1)
            )

            // Metadata
            HStack(spacing: 6) {
                Image(systemName: type.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(type.accent)
                Text(type.title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }

            Text(type.apiName)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(type.accent.opacity(0.85))

            Text(type.description)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.systemGray6).opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(isSelected ? type.accent.opacity(0.6) : Color.white.opacity(0.06), lineWidth: 1)
                )
        )
        .onTapGesture { onTap() }
        .onAppear {
            if type == .wave {
                withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                    wavePhase = 2 * .pi
                }
            }
        }
    }

    @ViewBuilder
    private var miniPreview: some View {
        GeometryReader { geo in
            let layout = makeLayout(size: geo.size)
            layout {
                ForEach(previewNodes) { node in
                    Circle()
                        .fill(node.color.opacity(0.85))
                        .frame(width: 14, height: 14)
                }
            }
        }
    }

    private func makeLayout(size: CGSize) -> AnyLayout {
        switch type {
        case .radial:  return AnyLayout(RadialLayout())
        case .spiral:  return AnyLayout(SpiralLayout(angularStep: 0.8))
        case .wave:    return AnyLayout(WaveLayout(amplitude: size.height * 0.3, frequency: 2, phase: wavePhase))
        case .flow:    return AnyLayout(FlowLayout(horizontalSpacing: 6, verticalSpacing: 6))
        case .masonry: return AnyLayout(MasonryLayout(columns: 3, spacing: 6))
        }
    }
}
