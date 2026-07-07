# LayoutForge

**Feature:** SwiftUI `Layout` Protocol (iOS 16+)

A production-quality iOS app that serves as an interactive laboratory for the SwiftUI `Layout` protocol introduced in iOS 16. LayoutForge implements five custom layout algorithms, a real-time force-directed physics simulation using `LayoutValueKey`, animated transitions with `AnyLayout`, and a computational benchmarking dashboard.

## Highlighted APIs

| API | Used In |
|-----|---------|
| `Layout` protocol — `sizeThatFits` + `placeSubviews` | All 5 custom layouts |
| `Layout.Cache` associated type | `FlowLayout`, `MasonryLayout` |
| `Layout` + `Animatable` — `animatableData` | `WaveLayout` (scrolling sine wave) |
| `AnyLayout` — type-erased layout switching | Lab view animated transitions |
| `LayoutValueKey` — push data from subview to layout | `ExternalPositionLayout` (physics) |
| `TimelineView(.animation)` | Physics simulation tick |
| `Canvas` | Edge drawing, grid background |
| `Swift Charts` — `BarMark`, `chartYAxis` | Metrics view |

## App Structure

```
LayoutForge/
├── Layouts/
│   ├── RadialLayout.swift          — Circle distribution (auto-scaled radius)
│   ├── SpiralLayout.swift          — Archimedes spiral: r = a + b·θ
│   ├── WaveLayout.swift            — Animatable sine wave
│   ├── FlowLayout.swift            — Word-wrap flow with Cache
│   ├── MasonryLayout.swift         — Pinterest staggered grid with Cache
│   └── ExternalPositionLayout.swift — LayoutValueKey injection for physics
├── ViewModels/
│   ├── LayoutLabViewModel.swift    — AnyLayout factory, wave phase
│   ├── PhysicsViewModel.swift      — Coulomb repulsion + Hooke springs + damping
│   └── MetricsViewModel.swift      — Nanosecond benchmarking via DispatchTime
└── Views/
    ├── LabView.swift               — Interactive switcher (AnyLayout animated transitions)
    ├── GalleryView.swift           — Live mini previews of all 5 layouts
    ├── PhysicsView.swift           — Force-directed graph with drag/pin gestures
    └── MetricsView.swift           — Swift Charts benchmark dashboard
```

## Architecture

Strict MVVM with `@MainActor` ViewModels and `ObservableObject`:

- **Models** — value types (`GraphNode`, `LayoutType`, `LayoutMetric`)
- **Layouts** — `struct` conformers to `Layout` (and `Animatable` for WaveLayout)
- **ViewModels** — `@MainActor final class` with `@Published` state
- **Views** — SwiftUI, zero business logic, purely declarative rendering

## Key Technical Details

### Switching layouts with animation
```swift
// AnyLayout wraps any Layout into a type-erased container.
// SwiftUI automatically animates subview positions between the two layouts.
let current: AnyLayout = AnyLayout(RadialLayout())
// later…
withAnimation(.spring()) {
    current = AnyLayout(SpiralLayout())
}
```

### Animatable Layout (WaveLayout)
```swift
struct WaveLayout: Layout, Animatable {
    var phase: Double
    var animatableData: Double {
        get { phase }
        set { phase = newValue }
    }
    // SwiftUI interpolates `phase` during withAnimation {},
    // calling placeSubviews with intermediate values → smooth wave scroll.
}
```

### LayoutValueKey — pushing data into the layout
```swift
enum NodePositionKey: LayoutValueKey {
    static let defaultValue: CGPoint = .zero
}
// In the content builder:
PhysicsNodeView(node: node)
    .layoutValue(key: NodePositionKey.self, value: node.position)
// In the layout:
let pos = subview[NodePositionKey.self]
subview.place(at: pos, anchor: .center, proposal: .unspecified)
```

## Apple Documentation

- [Layout — SwiftUI](https://developer.apple.com/documentation/swiftui/layout)
- [LayoutValueKey — SwiftUI](https://developer.apple.com/documentation/swiftui/layoutvaluekey)
- [AnyLayout — SwiftUI](https://developer.apple.com/documentation/swiftui/anylayout)
- [Animatable — SwiftUI](https://developer.apple.com/documentation/swiftui/animatable)
- [TimelineView — SwiftUI](https://developer.apple.com/documentation/swiftui/timelineview)

## Requirements

- iOS 16.2+
- Xcode 15+
- Swift 5.9
