import Foundation

struct LayoutMetric: Identifiable {
    let id = UUID()
    let layoutType: LayoutType
    let nodeCount: Int
    let durationNanoseconds: Double

    var durationMicroseconds: Double { durationNanoseconds / 1_000 }
    var durationMilliseconds: Double { durationNanoseconds / 1_000_000 }
}
