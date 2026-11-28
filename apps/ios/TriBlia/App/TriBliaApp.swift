import SwiftUI

@main
struct TriBliaApp: App {
    @State private var progress = PlayerProgress()

    var body: some Scene {
        WindowGroup {
            PathView()
                .environment(progress)
                .fontDesign(.rounded)
                .tint(Palette.blue)
        }
    }
}
