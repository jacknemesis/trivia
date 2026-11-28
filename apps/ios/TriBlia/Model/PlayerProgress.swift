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
        let s = Snapshot(completed: completed.sorted(), xp: xp, streakDays: streakDays, lastActiveDay: lastActiveDay, deviceID: deviceID)
        if let data = try? JSONEncoder().encode(s) { defaults.set(data, forKey: Self.key) }
    }
}
