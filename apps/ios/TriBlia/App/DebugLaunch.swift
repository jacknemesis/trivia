#if DEBUG
import Foundation

/// Modo de capturas (solo Debug). Permite llegar a cualquier estado sin tocar
/// la pantalla, para revisar el diseño con capturas del simulador:
///
///     xcrun simctl launch "TriBlia iPhone" app.triblia.ios \
///       -tribliaOpen filipenses-4-13 -tribliaAutoplay 5 -tribliaShow correct
///
/// - tribliaOpen: abre la lección de ese versículo al cargar el camino.
/// - tribliaAutoplay: responde bien los primeros N ejercicios.
/// - tribliaShow: deja el siguiente en `correct`, `wrong` o `input` (con
///   la respuesta puesta, sin comprobar).
/// - tribliaPush: pide el permiso de notificaciones al abrir, sin esperar a
///   terminar la primera lección (`-tribliaPush YES`).
/// - tribliaPlus: enciende TriBlia Plus aunque esté apagado en project.yml
///   (`-tribliaPlus YES`).
/// - tribliaPaywall: abre la pantalla de Plus al cargar el camino, con ese
///   placement (`-tribliaPaywall settings`). Enciende Plus.
/// - tribliaOnboarding: vuelve a la bienvenida y abre ese paso: `version`,
///   `nivel`, `prueba` o `resultado-<nivel>` (`resultado-raiz`).
/// - tribliaPlacementPicks: en la prueba, deja puestos los primeros N huecos.
/// - tribliaLevel: salta la bienvenida y empieza el camino en ese nivel
///   (`-tribliaLevel tronco`).
enum DebugLaunch {
    static var askPush: Bool { UserDefaults.standard.bool(forKey: "tribliaPush") }
    static var openVerse: String? { UserDefaults.standard.string(forKey: "tribliaOpen") }
    static var autoplay: Int { UserDefaults.standard.integer(forKey: "tribliaAutoplay") }
    static var show: String? { UserDefaults.standard.string(forKey: "tribliaShow") }
    static var paywall: String? { UserDefaults.standard.string(forKey: "tribliaPaywall") }
    static var plus: Bool { UserDefaults.standard.bool(forKey: "tribliaPlus") || paywall != nil }
    static var onboardingStep: String? { UserDefaults.standard.string(forKey: "tribliaOnboarding") }
    static var placementPicks: Int { UserDefaults.standard.integer(forKey: "tribliaPlacementPicks") }
    static var level: String? { UserDefaults.standard.string(forKey: "tribliaLevel") }

    /// Aplica tribliaOnboarding y tribliaLevel al progreso guardado.
    @MainActor static func apply(to progress: PlayerProgress) {
        if onboardingStep != nil { progress.resetOnboarding() }
        if let level { progress.finishOnboarding(version: BibleVersions.default, level: level) }
    }
}

extension LessonModel {
    func debugAutoplay() {
        for _ in 0..<DebugLaunch.autoplay where phase == .answering {
            if current.kind == .read { check(); continue }
            solveCurrent()
            check()
            next()
        }
        guard phase == .answering, let show = DebugLaunch.show else { return }
        switch show {
        case "correct": solveCurrent(); check()
        case "wrong": answerWrong(); check()
        case "input": solveCurrent()
        default: break
        }
    }

    private func solveCurrent() {
        let ex = current
        switch ex.kind {
        case .fillChoice, .where: selection = ex.answer
        case .firstLetters, .recall: typed = ex.answer
        case .order:
            var rest = ex.answer
            var used: [Int] = []
            let frags = ex.fragments ?? []
            while !rest.isEmpty, let i = frags.indices.first(where: { !used.contains($0) && rest.hasPrefix(frags[$0]) }) {
                used.append(i)
                rest = String(rest.dropFirst(frags[i].count)).trimmingCharacters(in: .whitespaces)
            }
            picked = used
        case .read, .unknown: break
        }
    }

    private func answerWrong() {
        let ex = current
        switch ex.kind {
        case .fillChoice, .where: selection = ex.options?.first { $0 != ex.answer }
        case .firstLetters, .recall: typed = "No me acuerdo"
        case .order: picked = Array((ex.fragments ?? []).indices.reversed())
        case .read, .unknown: break
        }
    }
}
#endif
