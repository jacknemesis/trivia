import AVFoundation
import Foundation

/// Los sonidos del juego. Los archivos están en assets/sonidos/app (AAC),
/// generados por assets/sonidos/generar.py; son provisionales y se cambian
/// sin tocar código mientras conserven el nombre.
enum SoundEffect: String, CaseIterable, Sendable {
    case toque
    case acierto
    case error
    case combo1 = "combo_1", combo2 = "combo_2", combo3 = "combo_3", combo4 = "combo_4", combo5 = "combo_5"
    case enFuego = "en_fuego"
    case leccionCompleta = "leccion_completa"
    case leccionFallida = "leccion_fallida"
    case racha
    case recompensa
    case dominado
    case nivel
    case reloj
    case relojFinal = "reloj_final"

    /// El sonido de una respuesta correcta según cuántas van seguidas: la
    /// primera suena «acierto», cada una después sube un escalón, la quinta
    /// enciende a Leo y desde ahí se queda en el escalón más alto.
    /// fireAt debe coincidir con LessonModel.fireAt (5).
    static func correct(combo: Int, fireAt: Int = 5) -> SoundEffect {
        if combo <= 1 { return .acierto }
        if combo == fireAt { return .enFuego }
        let steps: [SoundEffect] = [.combo1, .combo2, .combo3, .combo4, .combo5]
        let step = combo < fireAt ? combo - 2 : combo - 3
        return steps[min(max(step, 0), steps.count - 1)]
    }
}

/// Reproduce los efectos con poca latencia: cada archivo queda cargado.
/// Usa la sesión «ambient»: respeta el interruptor de silencio y no corta la
/// música que el usuario esté oyendo.
@MainActor
final class SoundPlayer {
    static let shared = SoundPlayer()

    private static let key = "triblia.sound.enabled"
    private var players: [SoundEffect: AVAudioPlayer] = [:]
    private let defaults: UserDefaults

    /// Se apaga desde ajustes. Por defecto suena.
    var enabled: Bool {
        get { defaults.object(forKey: Self.key) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Self.key) }
    }

    init(defaults: UserDefaults = .standard, bundle: Bundle = .main) {
        self.defaults = defaults
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        for effect in SoundEffect.allCases {
            guard let url = bundle.url(forResource: effect.rawValue, withExtension: "m4a"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.prepareToPlay()
            players[effect] = player
        }
    }

    /// Cuántos sonidos encontró en el bundle (para las pruebas).
    var loaded: Int { players.count }

    func play(_ effect: SoundEffect, after delay: TimeInterval = 0) {
        guard enabled, let player = players[effect] else { return }
        player.currentTime = 0
        if delay > 0 {
            player.play(atTime: player.deviceCurrentTime + delay)
        } else {
            player.play()
        }
    }
}
