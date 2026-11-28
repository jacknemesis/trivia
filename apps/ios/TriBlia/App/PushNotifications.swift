import os
import UIKit
import UserNotifications

/// Notificaciones push: pide permiso, registra el iPhone en APNs y le pasa el
/// token a la API, que es la que sabe cuándo toca repasar un versículo.
@MainActor
enum PushNotifications {
    static let log = Logger(subsystem: "app.triblia.ios", category: "push")

    /// Entorno de APNs del token. Las builds Debug que instala Xcode reciben
    /// tokens de sandbox; las de TestFlight y la App Store, de producción.
    static var environment: String {
        #if DEBUG
        "sandbox"
        #else
        "production"
        #endif
    }

    /// Muestra el aviso del sistema (solo la primera vez; después responde
    /// lo que el usuario ya eligió) y, si acepta, registra el dispositivo.
    static func requestPermission() async {
        let granted = (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        log.info("permiso de notificaciones: \(granted)")
        if granted { UIApplication.shared.registerForRemoteNotifications() }
    }

    /// Apple puede cambiar el token, así que se vuelve a registrar en cada
    /// arranque si el usuario ya dio permiso. No muestra ningún aviso.
    static func refreshIfAuthorized() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            UIApplication.shared.registerForRemoteNotifications()
        default:
            break
        }
    }
}

/// Recibe de iOS el token de APNs y muestra las notificaciones aunque la app
/// esté abierta.
@MainActor
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    /// Id anónimo del dispositivo con el que la API guarda la memoria y los
    /// tokens. Lo asigna TriBliaApp al arrancar.
    var deviceID: String?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        guard let deviceID else { return }
        PushNotifications.log.info("token de APNs recibido (\(PushNotifications.environment, privacy: .public))")
        Task {
            do {
                try await APIClient.shared.registerDevice(user: deviceID, token: token, environment: PushNotifications.environment)
            } catch {
                PushNotifications.log.error("no se pudo registrar el token en la API: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        PushNotifications.log.error("APNs rechazó el registro: \(error.localizedDescription, privacy: .public)")
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
