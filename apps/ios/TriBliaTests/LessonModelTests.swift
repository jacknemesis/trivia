import Testing
@testable import TriBlia

@MainActor
struct LessonModelTests {
    func choice(_ id: String, verse: String = "v1") -> Exercise {
        Exercise(id: id, kind: .fillChoice, verseId: verse, ref: "Juan 11:35", prompt: "Y lloró ____.", hint: nil,
                 options: ["Jesús", "Pedro", "Juan", "Dios"], fragments: nil, answer: "Jesús", review: false, xp: 10)
    }

    func lesson(_ exercises: [Exercise]) -> Lesson {
        Lesson(verseId: "v1", ref: "Juan 11:35", text: "Y lloró Jesús.", seed: 1, exercises: exercises)
    }

    func answer(_ m: LessonModel, _ option: String) {
        m.selection = option
        m.check()
        m.next()
    }

    @Test func fireAtFiveDoublesXP() {
        let m = LessonModel(lesson: lesson((1...6).map { choice("e\($0)") }))
        for _ in 1...4 { answer(m, "Jesús") }
        #expect(m.xpEarned == 40)
        #expect(!m.onFire)
        m.selection = "Jesús"
        m.check()
        #expect(m.justLit)
        #expect(m.emotion == .enfuego)
        #expect(m.xpEarned == 60)
        m.next()
        answer(m, "Jesús")
        #expect(m.xpEarned == 80)
        #expect(m.phase == .done)
        #expect(m.best == 6)
    }

    @Test func wrongAnswerComesBackOnce() {
        let m = LessonModel(lesson: lesson([choice("a"), choice("b")]))
        m.selection = "Pedro"
        m.check()
        #expect(m.phase == .wrong)
        #expect(m.requeuedNow)
        #expect(m.emotion == .triste)
        m.next()
        answer(m, "Jesús")          // b
        #expect(m.current.id == "a") // vuelve "a"
        #expect(m.total == 2)
        answer(m, "Pedro")          // falla otra vez: no se repite más
        #expect(m.phase == .done)
        #expect(m.correctFirstTry == 1)
        #expect(m.gradedCount == 2)
        #expect(m.verseResults["v1"] == false)
    }

    @Test func readSkipsGrading() {
        let read = Exercise(id: "r", kind: .read, verseId: "v1", ref: "Juan 11:35", prompt: "Y lloró Jesús.", hint: nil,
                            options: nil, fragments: nil, answer: "Y lloró Jesús.", review: false, xp: 0)
        let m = LessonModel(lesson: lesson([read, choice("a")]))
        #expect(m.canCheck)
        m.check()
        #expect(m.phase == .answering)
        #expect(m.current.id == "a")
        #expect(m.gradedCount == 0)
        #expect(m.answered == 1)
    }

    @Test func orderNeedsEveryFragment() {
        let ex = Exercise(id: "o", kind: .order, verseId: "v1", ref: "Juan 8:32", prompt: "Juan 8:32", hint: nil, options: nil,
                          fragments: ["la verdad os libertará.", "Y conoceréis la verdad, y"],
                          answer: "Y conoceréis la verdad, y la verdad os libertará.", review: false, xp: 20)
        let m = LessonModel(lesson: lesson([ex]))
        m.togglePick(1)
        #expect(!m.canCheck)
        m.togglePick(0)
        m.check()
        #expect(m.phase == .correct)
    }
}
