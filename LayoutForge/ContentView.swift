import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            LabView()
                .tabItem { Label("Lab", systemImage: "flask") }

            GalleryView()
                .tabItem { Label("Gallery", systemImage: "square.grid.2x2") }

            PhysicsView()
                .tabItem { Label("Physics", systemImage: "atom") }

            MetricsView()
                .tabItem { Label("Metrics", systemImage: "chart.bar.xaxis") }
        }
        .tint(.cyan)
    }
}
