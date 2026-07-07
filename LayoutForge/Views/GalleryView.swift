import SwiftUI

/// Gallery showing all 5 layout types with live mini previews.
struct GalleryView: View {
    @State private var selectedType: LayoutType = .radial

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(LayoutType.allCases) { type in
                        LayoutCard(type: type, isSelected: selectedType == type) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                selectedType = type
                            }
                        }
                    }
                }
                .padding()

                detailCard
                    .padding(.horizontal)
                    .padding(.bottom, 24)
            }
            .background(Color(red: 0.06, green: 0.06, blue: 0.12).ignoresSafeArea())
            .navigationTitle("Layout Gallery")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var detailCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: selectedType.icon)
                    .font(.title3.bold())
                    .foregroundStyle(selectedType.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedType.title)
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                    Text(selectedType.apiName)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(selectedType.accent)
                }
            }

            Text(selectedType.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            keyPointsSection
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(selectedType.accent.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(selectedType.accent.opacity(0.25), lineWidth: 1)
                )
        )
        .animation(.easeInOut(duration: 0.25), value: selectedType)
    }

    @ViewBuilder
    private var keyPointsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(keyPoints(for: selectedType), id: \.self) { point in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(selectedType.accent)
                        .padding(.top, 1)
                    Text(point)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func keyPoints(for type: LayoutType) -> [String] {
        switch type {
        case .radial:
            return [
                "Overrides sizeThatFits + placeSubviews",
                "Radius auto-scales: min(w,h) × 0.38",
                "startAngle shifts the entire ring rotation"
            ]
        case .spiral:
            return [
                "Archimedes spiral: r = a + b·θ",
                "coilSpacing controls turn density",
                "maxRadius clamps to container bounds"
            ]
        case .wave:
            return [
                "Conforms to Animatable via animatableData",
                "SwiftUI interpolates phase between states",
                "Use withAnimation { phase = target } to scroll"
            ]
        case .flow:
            return [
                "Custom Cache type avoids repeated sizeThatFits",
                "sizeThatFits computes layout & populates cache",
                "placeSubviews reads positions from cache"
            ]
        case .masonry:
            return [
                "Tracks per-column heights to find shortest column",
                "ProposedViewSize(width:height:nil) for natural height",
                "Cache stores computed positions and sizes"
            ]
        }
    }
}
