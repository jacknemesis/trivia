import Testing
@testable import TriBlia

@MainActor
struct SoundsTests {
    @Test func comboClimbsAndIgnitesAtFive() {
        #expect(LessonModel.fireAt == 5)
        let seq = (1...8).map { SoundEffect.correct(combo: $0) }
        #expect(seq == [.acierto, .combo1, .combo2, .combo3, .enFuego, .combo4, .combo5, .combo5])
    }

    @Test func everySoundIsInTheBundle() {
        #expect(SoundPlayer.shared.loaded == SoundEffect.allCases.count)
    }
}
