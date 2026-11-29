import SwiftUI

@main
struct TriBliaApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @State private var progress: PlayerProgress
    @State private var purchases: Purchases

    init() {
        let progress = PlayerProgress()
        #if DEBUG
        DebugLaunch.apply(to: progress)
        #endif
        let user = progress.deviceID
        _progress = State(initialValue: progress)
        _purchases = State(initialValue: Purchases(deviceID: user) { jws in
            try await APIClient.shared.reportPurchase(user: user, signedTransaction: jws)
        })
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if progress.needsOnboarding {
                    OnboardingView().transition(.opacity)
                } else {
                    PathView().transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: progress.needsOnboarding)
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
