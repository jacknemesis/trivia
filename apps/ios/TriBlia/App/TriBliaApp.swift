import SwiftUI

@main
struct TriBliaApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate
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
                .task {
                    appDelegate.deviceID = progress.deviceID
                    #if DEBUG
                    if DebugLaunch.askPush { await PushNotifications.requestPermission() }
                    #endif
                    await PushNotifications.refreshIfAuthorized()
                }
        }
    }
}
