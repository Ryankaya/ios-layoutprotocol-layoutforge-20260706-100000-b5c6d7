import SwiftUI

@MainActor
final class MetricsViewModel: ObservableObject {
    @Published var metrics: [LayoutMetric] = []
    @Published var isBenchmarking: Bool = false
    @Published var selectedNodeCount: Int = 30
    @Published var iterationCount: Int = 2000

    func runBenchmark() async {
        guard !isBenchmarking else { return }
        isBenchmarking = true
        metrics = []

        for type in LayoutType.allCases {
            let ns = await benchmark(type, nodeCount: selectedNodeCount)
            let metric = LayoutMetric(layoutType: type,
                                      nodeCount: selectedNodeCount,
                                      durationNanoseconds: ns)
            metrics.append(metric)
            // Small delay so SwiftUI can animate the chart bars appearing
            try? await Task.sleep(nanoseconds: 150_000_000)
        }

        isBenchmarking = false
    }

    // MARK: - Private benchmarking

    private func benchmark(_ type: LayoutType, nodeCount n: Int) async -> Double {
        let iters = iterationCount
        return await Task.detached(priority: .userInitiated) {
            let bounds = CGRect(x: 0, y: 0, width: 390, height: 600)
            let start = DispatchTime.now().uptimeNanoseconds

            switch type {
            case .radial:
                for _ in 0..<iters {
                    let step = 2 * Double.pi / Double(n)
                    let r: CGFloat = 140
                    let cx: CGFloat = 195, cy: CGFloat = 300
                    for i in 0..<n {
                        let angle = -.pi / 2 + step * Double(i)
                        _ = CGPoint(x: cx + CGFloat(cos(angle)) * r,
                                    y: cy + CGFloat(sin(angle)) * r)
                    }
                }
            case .spiral:
                for _ in 0..<iters {
                    let b: CGFloat = 32 / (2 * .pi)
                    let cx: CGFloat = 195, cy: CGFloat = 300
                    for i in 0..<n {
                        let t = 0.6 * Double(i)
                        let r = min(16 + b * CGFloat(t), 140)
                        _ = CGPoint(x: cx + CGFloat(cos(t)) * r,
                                    y: cy + CGFloat(sin(t)) * r)
                    }
                }
            case .wave:
                for _ in 0..<iters {
                    let step = bounds.width / CGFloat(n - 1)
                    for i in 0..<n {
                        let x = CGFloat(i) * step
                        let t = 2 * (CGFloat(i) / CGFloat(n - 1)) * 2 * .pi
                        _ = CGPoint(x: x, y: bounds.midY + 90 * sin(t))
                    }
                }
            case .flow:
                for _ in 0..<iters {
                    var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 44
                    for i in 0..<n {
                        let w: CGFloat = 44 + CGFloat(i % 4) * 6
                        if x + w > bounds.width, x > 0 { x = 0; y += rowH + 10; rowH = 44 }
                        x += w + 10
                    }
                    _ = y + rowH
                }
            case .masonry:
                for _ in 0..<iters {
                    let cols = 3
                    let cw = (bounds.width - CGFloat(cols - 1) * 10) / CGFloat(cols)
                    var ch = Array(repeating: CGFloat(0), count: cols)
                    for i in 0..<n {
                        let col = ch.indices.min(by: { ch[$0] < ch[$1] }) ?? 0
                        let h: CGFloat = cw + CGFloat(i % 4) * 12
                        ch[col] += h + 10
                        _ = CGFloat(col) * (cw + 10)
                    }
                }
            }

            let elapsed = DispatchTime.now().uptimeNanoseconds - start
            return Double(elapsed) / Double(iters)
        }.value
    }
}
