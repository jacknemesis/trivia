import Foundation
import Testing
@testable import TriBlia

@MainActor
struct PlayerProgressTests {
    let calendar = Calendar(identifier: .gregorian)

    func fresh() -> PlayerProgress {
        let suite = "triblia.tests.\(UUID().uuidString)"
        return PlayerProgress(defaults: UserDefaults(suiteName: suite)!, calendar: calendar)
    }

    func day(_ d: Int, hour: Int = 10) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: d, hour: hour))!
    }

    @Test func streakGrowsOncePerDay() {
        let p = fresh()
        p.finishLesson(verseID: "a", xpEarned: 50, now: day(1))
        p.finishLesson(verseID: "b", xpEarned: 30, now: day(1, hour: 20))
        #expect(p.currentStreak(now: day(1)) == 1)
        p.finishLesson(verseID: "c", xpEarned: 10, now: day(2))
        #expect(p.currentStreak(now: day(2)) == 2)
        #expect(p.xp == 90)
        #expect(p.completed == ["a", "b", "c"])
    }

    @Test func missingADayResetsTheStreak() {
        let p = fresh()
        p.finishLesson(verseID: "a", xpEarned: 10, now: day(1))
        p.finishLesson(verseID: "b", xpEarned: 10, now: day(2))
        #expect(p.currentStreak(now: day(3)) == 2) // ayer jugó: sigue viva
        #expect(p.currentStreak(now: day(4)) == 0)
        p.finishLesson(verseID: "c", xpEarned: 10, now: day(4))
        #expect(p.currentStreak(now: day(4)) == 1)
    }
}

@MainActor
struct OnboardingProgressTests {
    @Test func onboardingIsSavedAndKnownVersesCount() {
        let suite = "triblia.tests.\(UUID().uuidString)"
        let p = PlayerProgress(defaults: UserDefaults(suiteName: suite)!)
        #expect(p.needsOnboarding)
        #expect(p.activeVersion == "RV1909")
        p.finishOnboarding(version: "RV1909", level: "raiz", known: ["juan-3-16", "jeremias-29-11"])
        #expect(!p.needsOnboarding)
        #expect(p.completed == ["juan-3-16", "jeremias-29-11"])
        // Lo que acertó en la prueba no da XP ni racha: no jugó una lección.
        #expect(p.xp == 0 && p.currentStreak() == 0)

        let reopened = PlayerProgress(defaults: UserDefaults(suiteName: suite)!)
        #expect(reopened.startLevel == "raiz")
        #expect(reopened.version == "RV1909")
        reopened.resetOnboarding()
        #expect(reopened.needsOnboarding)
        #expect(reopened.completed.count == 2)
    }

    @Test func placementLevels() {
        #expect((0...6).map(Levels.placed) == ["semilla", "semilla", "semilla", "raiz", "raiz", "tronco", "fruto"])
    }
}
