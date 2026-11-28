import SwiftUI

@main
struct TriBliaApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @State private var progress: PlayerProgress
    @State private var purchases: Purchases

    init() {
        let progress = PlayerProgress()
        let user = progress.deviceID
        _progress = State(initialValue: progress)
        _purchases = State(initialValue: Purchases(deviceID: user) { jws in
            try await APIClient.shared.reportPurchase(user: user, signedTransaction: jws)
        })
    }

    var body: some Scene {
        WindowGroup {
            PathView()
                .environment(progress)
                .environment(purchases)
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
                .task {
                    if PlusFeature.enabled { await purchases.start() }
                }
        }
    }
}
