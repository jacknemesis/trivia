import SwiftUI
import UIKit

/// Elenco provisional (docs/origen/TriBlia/documentos/02_notas.md, nota 05).
enum CastMember: String, CaseIterable, Sendable {
    case leo, tomas, sara, daniel, elias

    var displayName: String {
        switch self {
        case .leo: "Leo"
        case .tomas: "Tomás"
        case .sara: "Sara"
        case .daniel: "Daniel"
        case .elias: "Elías"
        }
    }
}

/// Emociones de la hoja de Leo (propuesta 4). El Leo 3D final y las
/// animaciones de Masko traerán una pieza por emoción.
enum Emotion: String, CaseIterable, Sendable {
    case feliz, orgulloso, sorprendido, pensando, triste, enfuego, dormido
}

/// Muestra a un personaje con una emoción.
///
/// Orden de búsqueda del recurso: `<personaje>-<emoción>` y luego
/// `<personaje>`. Hoy solo hay imágenes fijas; cuando lleguen las animaciones
/// generadas con Masko, este es el único lugar que cambia: se reproduce el
/// clip `<personaje>-<emoción>` y la imagen fija queda como respaldo.
/// Mientras falte la pieza de una emoción, se sugiere con movimiento.
struct CharacterAvatar: View {
    let member: CastMember
    var emotion: Emotion = .feliz
    var size: CGFloat = 200

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bob = false

    private var assetName: String {
        let specific = "\(member.rawValue)-\(emotion.rawValue)"
        return UIImage(named: specific) != nil ? specific : member.rawValue
    }

    private var hasOwnArt: Bool { assetName != member.rawValue }

    var body: some View {
        Image(assetName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .saturation(emotion == .triste && !hasOwnArt ? 0.55 : 1)
            // Las ilustraciones vienen con fondo blanco; multiplicar lo vuelve
            // transparente sobre la UI clara. Va después de cualquier filtro de
            // color, o el fondo blanco reaparece. Con piezas con alfa sobra.
            .blendMode(.multiply)
            .rotationEffect(.degrees(tilt), anchor: .bottom)
            .scaleEffect(emotion == .sorprendido && !hasOwnArt ? 1.04 : 1, anchor: .bottom)
            .offset(y: (emotion == .triste && !hasOwnArt ? 8 : 0) + (bob ? -6 : 0))
            .overlay(alignment: .top) {
                if emotion == .enfuego { FlameCrown(size: size) }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.55), value: emotion)
            .onAppear {
                guard !reduceMotion, emotion != .dormido else { return }
                withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) { bob = true }
            }
            .accessibilityLabel("\(member.displayName), \(emotion.rawValue)")
    }

    private var tilt: Double {
        guard !hasOwnArt else { return 0 }
        switch emotion {
        case .pensando: return 5
        case .triste: return -4
        default: return 0
        }
    }
}

/// Llamas sobre la melena cuando la racha llega a 5.
private struct FlameCrown: View {
    let size: CGFloat
    @State private var flicker = false

    var body: some View {
        HStack(spacing: -size * 0.04) {
            ForEach(0..<3) { i in
                Image(systemName: "flame.fill")
                    .font(.system(size: size * (i == 1 ? 0.2 : 0.14)))
                    .foregroundStyle(LinearGradient(colors: [Palette.glow, Palette.fire], startPoint: .top, endPoint: .bottom))
                    .scaleEffect(flicker ? 1.08 : 0.94, anchor: .bottom)
                    .animation(.easeInOut(duration: 0.35 + Double(i) * 0.08).repeatForever(), value: flicker)
            }
        }
        .offset(y: -size * 0.06)
        .transition(.scale(scale: 0.3, anchor: .bottom).combined(with: .opacity))
        .onAppear { flicker = true }
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack {
        HStack { ForEach([Emotion.feliz, .orgulloso, .triste], id: \.self) { CharacterAvatar(member: .leo, emotion: $0, size: 110) } }
        HStack { ForEach([Emotion.pensando, .sorprendido, .enfuego], id: \.self) { CharacterAvatar(member: .leo, emotion: $0, size: 110) } }
        HStack { ForEach([CastMember.tomas, .sara, .daniel, .elias], id: \.self) { CharacterAvatar(member: $0, size: 80) } }
    }
}
