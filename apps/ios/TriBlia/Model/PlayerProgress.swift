import Foundation
import Observation

/// Progreso local del jugador: versículos aprendidos, XP y racha de días.
/// Vive en el dispositivo hasta que existan cuentas; el motor de repaso
/// (qué versículo toca repasar) vive en la API.
@MainActor @Observable
final class PlayerProgress {
    private(set) var completed: Set<String> = []
    private(set) var xp = 0
    private(set) var streakDays = 0
    private(set) var lastActiveDay: Date?
    /// Versión de la Biblia elegida; nil hasta terminar la bienvenida.
    private(set) var version: String?
    /// Nivel donde empieza el camino (lo da la prueba de ubicación).
    private(set) var startLevel: String?
    /// Id anónimo del dispositivo con el que la API guarda la memoria.
    let deviceID: String

    private let defaults: UserDefaults
    private let calendar: Calendar
    private static let key = "triblia.progress.v1"

    private struct Snapshot: Codable {
        var completed: [String]
        var xp: Int
        var streakDays: Int
        var lastActiveDay: Date?
        var deviceID: String
        var version: String?
        var startLevel: String?
    }

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
        if let data = defaults.data(forKey: Self.key),
           let s = try? JSONDecoder().decode(Snapshot.self, from: data) {
            completed = Set(s.completed)
            xp = s.xp
            streakDays = s.streakDays
            lastActiveDay = s.lastActiveDay
            deviceID = s.deviceID
            version = s.version
            startLevel = s.startLevel
        } else {
            deviceID = "ios-" + UUID().uuidString.lowercased()
        }
    }

    /// La racha cuenta si jugaste hoy o ayer; si no, ya se perdió.
    func currentStreak(now: Date = .now) -> Int {
        guard let last = lastActiveDay else { return 0 }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: last), to: calendar.startOfDay(for: now)).day ?? 0
        return days <= 1 ? streakDays : 0
    }

    func playedToday(now: Date = .now) -> Bool {
        lastActiveDay.map { calendar.isDate($0, inSameDayAs: now) } ?? false
    }

    /// Falta la bienvenida: elegir versión y nivel.
    var needsOnboarding: Bool { version == nil || startLevel == nil }

    /// La versión con la que se practica (RV1909 mientras no haya otra).
    var activeVersion: String { version ?? BibleVersions.default }

    /// Cierra la bienvenida. Lo que acertó en la prueba cuenta como
    /// aprendido: ya se lo sabe y entra al repaso.
    func finishOnboarding(version: String, level: String, known: [String] = []) {
        self.version = version
        startLevel = level
        completed.formUnion(known)
        save()
    }

    /// Vuelve a la bienvenida (para repetir la prueba o cambiar de versión).
    func resetOnboarding() {
        version = nil
        startLevel = nil
        save()
    }

    func finishLesson(verseID: String, xpEarned: Int, now: Date = .now) {
        completed.insert(verseID)
        xp += xpEarned
        if !playedToday(now: now) {
            streakDays = currentStreak(now: now) + 1
            lastActiveDay = now
        }
        save()
    }

    private func save() {
        let s = Snapshot(completed: completed.sorted(), xp: xp, streakDays: streakDays, lastActiveDay: lastActiveDay, deviceID: deviceID, version: version, startLevel: startLevel)
        if let data = try? JSONEncoder().encode(s) { defaults.set(data, forKey: Self.key) }
    }
}

enum BibleVersions {
    /// La única con texto mientras llegan las licencias.
    static let `default` = "RV1909"
}

/// Los niveles del camino, de menor a mayor.
enum Levels {
    static let order = ["semilla", "raiz", "tronco", "fruto"]

    static func rank(_ id: String) -> Int { order.firstIndex(of: id) ?? 0 }

    static func title(_ id: String) -> String {
        switch id {
        case "raiz": "Raíz"
        case "tronco": "Tronco"
        case "fruto": "Fruto"
        default: "Semilla"
        }
    }

    /// 0–2 aciertos Semilla, 3–4 Raíz, 5 Tronco, 6 Fruto (igual que la API).
    static func placed(correct: Int) -> String {
        switch correct {
        case 6...: "fruto"
        case 5: "tronco"
        case 3...4: "raiz"
        default: "semilla"
        }
    }
}
