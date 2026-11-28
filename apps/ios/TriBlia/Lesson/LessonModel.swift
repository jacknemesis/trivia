import Foundation
import Observation

/// Estado de una lección en curso. Sigue la lógica de la propuesta 4:
/// la racha de aciertos enciende a Leo a los 5 y desde ahí el XP se duplica.
/// Lo que se falla vuelve al final de la lección una vez ("lo repasamos pronto").
@MainActor @Observable
final class LessonModel {
    enum Phase: Equatable { case answering, correct, wrong, done }

    static let fireAt = 5

    let lesson: Lesson
    private(set) var queue: [Exercise]
    private(set) var index = 0
    private(set) var phase: Phase = .answering

    // Respuesta en curso
    var selection: String?
    var picked: [Int] = []
    var typed = ""
    private(set) var lastGrade: TypedGrade?

    // Marcador
    private(set) var combo = 0
    private(set) var best = 0
    private(set) var xpEarned = 0
    private(set) var lastGain = 0
    /// Ejercicios originales ya respondidos (mueve la barra de progreso).
    private(set) var answered = 0
    private(set) var correctFirstTry = 0
    private(set) var gradedCount = 0
    private(set) var requeuedNow = false
    private var requeued: Set<String> = []
    private var firstTry: [String: [Bool]] = [:]

    init(lesson: Lesson) {
        self.lesson = lesson
        self.queue = lesson.exercises.filter { $0.kind != .unknown }
    }

    var total: Int { queue.count - requeued.count }
    var current: Exercise { queue[min(index, queue.count - 1)] }
    var onFire: Bool { combo >= Self.fireAt }
    /// Acaba de llegar a 5 seguidos con esta respuesta.
    var justLit: Bool { phase == .correct && combo == Self.fireAt }
    private var isRetry: Bool { index >= total }

    var hasInput: Bool {
        switch current.kind {
        case .fillChoice, .where: selection != nil
        case .order: !picked.isEmpty
        case .firstLetters, .recall: !typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .read, .unknown: false
        }
    }

    var canCheck: Bool {
        switch current.kind {
        case .read, .unknown: true
        case .order: picked.count == (current.fragments?.count ?? 0)
        default: hasInput
        }
    }

    var emotion: Emotion {
        switch phase {
        case .done: .feliz
        case .wrong: .triste
        case .correct: onFire ? .enfuego : .orgulloso
        case .answering:
            if onFire { .enfuego } else if hasInput { .pensando } else if index > 0 { .feliz } else { .sorprendido }
        }
    }

    // MARK: - Acciones

    func togglePick(_ fragment: Int) {
        guard phase == .answering else { return }
        if let i = picked.firstIndex(of: fragment) { picked.remove(at: i) } else { picked.append(fragment) }
    }

    func check() {
        guard phase == .answering, canCheck else { return }
        let ex = current
        if ex.kind == .read || ex.kind == .unknown {
            if !isRetry { answered += 1 }
            advance()
            return
        }
        let good: Bool
        switch ex.kind {
        case .fillChoice, .where:
            good = selection == ex.answer
        case .order:
            let frags = ex.fragments ?? []
            good = Grader.sameText(picked.map { frags[$0] }.joined(separator: " "), ex.answer)
        case .firstLetters, .recall:
            let g = Grader.grade(typed, answer: ex.answer)
            lastGrade = g
            good = g.correct
        case .read, .unknown:
            good = true
        }

        if !isRetry {
            answered += 1
            gradedCount += 1
            if good { correctFirstTry += 1 }
            firstTry[ex.verseId, default: []].append(good)
        }
        requeuedNow = false
        if good {
            combo += 1
            best = max(best, combo)
            lastGain = ex.xp * (onFire ? 2 : 1)
            xpEarned += lastGain
            phase = .correct
        } else {
            combo = 0
            lastGain = 0
            if !requeued.contains(ex.id) {
                requeued.insert(ex.id)
                queue.append(ex)
                requeuedNow = true
            }
            phase = .wrong
        }
    }

    func next() {
        guard phase == .correct || phase == .wrong else { return }
        advance()
    }

    private func advance() {
        selection = nil
        picked = []
        typed = ""
        lastGrade = nil
        if index + 1 >= queue.count {
            phase = .done
        } else {
            index += 1
            phase = .answering
        }
    }

    /// Resultado por versículo para el motor de repaso: se da por recordado
    /// si acertó al menos 3 de cada 4 ejercicios al primer intento.
    var verseResults: [String: Bool] {
        firstTry.mapValues { tries in
            Double(tries.filter { $0 }.count) / Double(max(tries.count, 1)) >= 0.75
        }
    }
}
