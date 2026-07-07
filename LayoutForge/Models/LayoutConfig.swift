import SwiftUI

enum LayoutType: String, CaseIterable, Identifiable {
    case radial, spiral, wave, flow, masonry

    var id: String { rawValue }

    var title: String {
        switch self {
        case .radial:  return "Radial"
        case .spiral:  return "Spiral"
        case .wave:    return "Wave"
        case .flow:    return "Flow"
        case .masonry: return "Masonry"
        }
    }

    var icon: String {
        switch self {
        case .radial:  return "circle.hexagongrid"
        case .spiral:  return "tornado"
        case .wave:    return "waveform"
        case .flow:    return "arrow.left.and.right.text.vertical"
        case .masonry: return "square.grid.3x3.square"
        }
    }

    var description: String {
        switch self {
        case .radial:
            return "Distributes subviews evenly around a circle. Radius auto-scales to container."
        case .spiral:
            return "Places subviews along an Archimedes spiral — r = a + b·θ — from center outward."
        case .wave:
            return "Animatable Layout: subviews ride a sine wave whose phase is interpolated by SwiftUI."
        case .flow:
            return "Word-wrap flow: fills left-to-right, breaks to next row on overflow. Uses Cache."
        case .masonry:
            return "Staggered grid: each item placed in the shortest column. Pinterest-style. Uses Cache."
        }
    }

    var accent: Color {
        switch self {
        case .radial:  return .cyan
        case .spiral:  return .purple
        case .wave:    return .green
        case .flow:    return .orange
        case .masonry: return .pink
        }
    }

    var apiName: String {
        switch self {
        case .radial:  return "RadialLayout"
        case .spiral:  return "SpiralLayout"
        case .wave:    return "WaveLayout : Animatable"
        case .flow:    return "FlowLayout + Cache"
        case .masonry: return "MasonryLayout + Cache"
        }
    }

    var usesUniformNodes: Bool {
        switch self {
        case .radial, .spiral, .wave: return true
        case .flow, .masonry: return false
        }
    }
}
