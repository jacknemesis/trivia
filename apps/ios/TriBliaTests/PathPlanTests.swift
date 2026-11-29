import Testing
@testable import TriBlia

struct PathPlanTests {
    func verse(_ id: String, _ level: String, bonus: Bool = false) -> PathVerse {
        PathVerse(id: id, ref: id, theme: "", words: 20, difficulty: "easy", category: "animo", level: level, bonus: bonus)
    }

    var verses: [PathVerse] {
        [verse("a", "semilla"), verse("b", "semilla", bonus: true), verse("c", "raiz"), verse("d", "raiz"), verse("e", "tronco")]
    }

    @Test func startsAtTheFirstVerseOfThePlacedLevel() {
        #expect(PathPlan.currentID(verses, completed: [], startLevel: "semilla") == "a")
        #expect(PathPlan.currentID(verses, completed: [], startLevel: "raiz") == "c")
        #expect(PathPlan.currentID(verses, completed: ["c"], startLevel: "raiz") == "d")
        #expect(PathPlan.currentID(verses, completed: ["a", "b", "c", "d", "e"], startLevel: "semilla") == nil)
    }

    @Test func earlierLevelsStayOpen() {
        let current = PathPlan.currentID(verses, completed: ["c"], startLevel: "raiz")
        let states = verses.map { PathPlan.state(of: $0, currentID: current, completed: ["c"], startLevel: "raiz") }
        #expect(states == [.open, .open, .done, .current, .locked])
    }
}
