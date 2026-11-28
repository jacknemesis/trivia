import Foundation

// Espejo de las respuestas de la API de Go (backend/internal/httpapi).

struct Translation: Decodable, Sendable, Hashable {
    let id: String
    let name: String
    let license: String
}

struct PathResponse: Decodable, Sendable {
    let translation: Translation
    let sections: [PathSection]

    /// Todos los versículos en el orden del camino.
    var orderedVerses: [PathVerse] { sections.flatMap { $0.units.flatMap(\.verses) } }
}

struct PathSection: Decodable, Sendable, Identifiable {
    let id: Int
    let title: String
    let units: [PathUnit]
}

struct PathUnit: Decodable, Sendable, Identifiable {
    let id: String
    let verses: [PathVerse]
}

struct PathVerse: Decodable, Sendable, Identifiable, Hashable {
    let id: String
    let ref: String
    let theme: String
    let words: Int
    let difficulty: String
}

enum ExerciseKind: String, Decodable, Sendable {
    case read
    case fillChoice = "fill_choice"
    case order
    case `where`
    case firstLetters = "first_letters"
    case recall
    /// Un tipo que esta versión de la app todavía no sabe mostrar.
    case unknown

    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = ExerciseKind(rawValue: raw) ?? .unknown
    }

    var isTyped: Bool { self == .firstLetters || self == .recall }
    var isChoice: Bool { self == .fillChoice || self == .where }
}

struct Exercise: Decodable, Sendable, Identifiable, Hashable {
    let id: String
    let kind: ExerciseKind
    let verseId: String
    let ref: String
    let prompt: String
    let hint: String?
    let options: [String]?
    let fragments: [String]?
    let answer: String
    let review: Bool
    let xp: Int
}

struct Lesson: Decodable, Sendable {
    let verseId: String
    let ref: String
    let text: String
    let seed: UInt64
    let exercises: [Exercise]
}

struct MemoryView: Decodable, Sendable {
    let verseId: String
    let halfLifeDays: Double
    let due: Bool
    let mastered: Bool
}
