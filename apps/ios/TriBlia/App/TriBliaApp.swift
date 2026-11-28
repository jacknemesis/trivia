import SwiftUI

@main
struct TriBliaApp: App {
    @State private var progress = PlayerProgress()

    var body: some Scene {
        WindowGroup {
            PathView()
                .environment(progress)
                // Nunito para el texto sin fuente propia; los símbolos
                // conservan el diseño redondeado del sistema.
                .font(.tb(17, .regular))
                .fontDesign(.rounded)
                .tint(Palette.blue)
        }
    }
}
