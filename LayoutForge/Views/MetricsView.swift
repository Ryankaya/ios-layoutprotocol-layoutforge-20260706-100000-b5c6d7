import SwiftUI
import Charts

/// Benchmarks each layout's computational cost and displays Swift Charts.
struct MetricsView: View {
    @StateObject private var vm = MetricsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    configSection
                    benchmarkButton
                    if !vm.metrics.isEmpty {
                        chartSection
                        tableSection
                    }
                    if vm.metrics.isEmpty && !vm.isBenchmarking {
                        emptyState
                    }
                }
                .padding()
            }
            .background(Color(red: 0.06, green: 0.06, blue: 0.12).ignoresSafeArea())
            .navigationTitle("Layout Metrics")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Sections

    private var configSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Configuration", icon: "gearshape")

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Node Count")
                        .font(.caption).foregroundStyle(.secondary)
                    Text("\(vm.selectedNodeCount)")
                        .font(.title3.bold()).foregroundStyle(.white)
                }
                Spacer()
                Stepper("", value: $vm.selectedNodeCount, in: 5...100, step: 5)
                    .labelsHidden()
            }

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Iterations")
                        .font(.caption).foregroundStyle(.secondary)
                    Text("\(vm.iterationCount)")
                        .font(.title3.bold()).foregroundStyle(.white)
                }
                Spacer()
                Stepper("", value: $vm.iterationCount, in: 100...10000, step: 500)
                    .labelsHidden()
            }
        }
        .cardStyle()
    }

    private var benchmarkButton: some View {
        Button {
            Task { await vm.runBenchmark() }
        } label: {
            HStack(spacing: 8) {
                if vm.isBenchmarking {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.8)
                    Text("Benchmarking…")
                } else {
                    Image(systemName: "speedometer")
                    Text("Run Benchmark")
                }
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(vm.isBenchmarking ? Color.cyan.opacity(0.5) : Color.cyan)
            )
        }
        .buttonStyle(.plain)
        .disabled(vm.isBenchmarking)
    }

    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "ns per layout call", icon: "chart.bar.fill")

            Chart(vm.metrics) { m in
                BarMark(
                    x: .value("Layout", m.layoutType.title),
                    y: .value("ns", m.durationNanoseconds)
                )
                .foregroundStyle(m.layoutType.accent.gradient)
                .cornerRadius(6)
                .annotation(position: .top, alignment: .center) {
                    Text(String(format: "%.0f", m.durationNanoseconds))
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.white.opacity(0.1))
                    AxisValueLabel()
                        .foregroundStyle(Color.secondary)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color.secondary)
                }
            }
            .frame(height: 200)
        }
        .cardStyle()
    }

    private var tableSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Detail Results", icon: "tablecells")

            ForEach(vm.metrics) { m in
                HStack(spacing: 12) {
                    Circle()
                        .fill(m.layoutType.accent)
                        .frame(width: 8, height: 8)
                    Text(m.layoutType.title)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 70, alignment: .leading)

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(String(format: "%.1f ns", m.durationNanoseconds))
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundStyle(m.layoutType.accent)
                        Text("\(m.nodeCount) nodes")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 6)
                if m.id != vm.metrics.last?.id {
                    Divider().opacity(0.2)
                }
            }
        }
        .cardStyle()
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar")
                .font(.system(size: 48))
                .foregroundStyle(.cyan.opacity(0.5))
            Text("Tap Run Benchmark to measure each layout's computation cost.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }
}

// MARK: - Helpers

private struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        Label(title, systemImage: icon)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(.secondary)
    }
}

private extension View {
    func cardStyle() -> some View {
        self
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(.systemGray6).opacity(0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
    }
}
