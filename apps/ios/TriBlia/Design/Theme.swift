import SwiftUI

/// Paleta de la propuesta 4 (Leo reacciona): UI blanca, azul para la acción,
/// verde y rojo para el resultado y naranja fuego para la racha.
enum Palette {
    static let ink = Color(hex: 0x1F2433)
    static let inkSoft = Color(hex: 0x5A6078)
    static let muted = Color(hex: 0x8A90A6)
    static let faded = Color(hex: 0xB4B9CA)
    static let line = Color(hex: 0xE8EAF1)
    static let track = Color(hex: 0xEEF0F5)
    static let trackShadow = Color(hex: 0xE2E5EE)
    static let disabledText = Color(hex: 0xA3A9BC)

    static let blue = Color(hex: 0x3B82F6)
    static let blueDeep = Color(hex: 0x2563C9)
    static let blueInk = Color(hex: 0x1D4ED8)
    static let blueTint = Color(hex: 0xEEF5FF)

    static let green = Color(hex: 0x22C55E)
    static let greenInk = Color(hex: 0x15803D)
    static let greenTint = Color(hex: 0xEAF9EF)

    static let red = Color(hex: 0xEF4444)
    static let redInk = Color(hex: 0xB91C1C)
    static let redTint = Color(hex: 0xFFECEC)

    static let fire = Color(hex: 0xFF6A1A)
    static let fireDeep = Color(hex: 0xC2410C)
    static let fireInk = Color(hex: 0xE8590C)
    static let fireTint = Color(hex: 0xFFF1E6)
    static let glow = Color(hex: 0xFFB03A)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

extension Font {
    /// Nunito, la tipografía de la P4. Las variantes van en Resources/Fonts y
    /// se registran con UIAppFonts (project.yml). El tamaño es fijo, como el
    /// diseño; `.heavy` es ExtraBold (800).
    static func tb(_ size: CGFloat, _ weight: Font.Weight = .heavy) -> Font {
        .custom(Nunito.face(for: weight), fixedSize: size)
    }
}

enum Nunito {
    static func face(for weight: Font.Weight) -> String {
        switch weight {
        case .black: "Nunito-Black"
        case .heavy: "Nunito-ExtraBold"
        case .bold: "Nunito-Bold"
        case .semibold, .medium: "Nunito-SemiBold"
        default: "Nunito-Regular"
        }
    }
}

/// Botón "con relieve": base de color con un borde inferior más oscuro que
/// se hunde al tocarlo. Es la firma táctil de la P4.
struct ChunkyButtonStyle: ButtonStyle {
    var fill: Color
    var edge: Color
    var text: Color = .white
    var height: CGFloat = 54
    var depth: CGFloat = 4
    var border: Color?
    var font: Font = .tb(16, .black)
    var tracking: CGFloat = 1

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(font)
            .tracking(tracking)
            .foregroundStyle(text)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(fill, in: .rect(cornerRadius: 16))
            .overlay {
                if let border { RoundedRectangle(cornerRadius: 16).strokeBorder(border, lineWidth: 2) }
            }
            .background(edge, in: RoundedRectangle(cornerRadius: 16).offset(y: pressed ? 0 : depth))
            .offset(y: pressed ? depth : 0)
            .animation(.spring(duration: 0.15), value: pressed)
    }
}

/// Baldosa con relieve para elegir una opción (plan, versión, nivel): la
/// elegida se pinta de azul.
struct TileStyle: ButtonStyle {
    let selected: Bool

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let edge = selected ? Palette.blueDeep : Palette.trackShadow
        configuration.label
            .background(selected ? Palette.blueTint : .white, in: .rect(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(selected ? Palette.blue : Palette.line, lineWidth: 2))
            .background(edge, in: RoundedRectangle(cornerRadius: 16).offset(y: pressed ? 0 : 4))
            .offset(y: pressed ? 4 : 0)
            .animation(.spring(duration: 0.15), value: pressed)
    }
}

extension ButtonStyle where Self == ChunkyButtonStyle {
    static var primary: ChunkyButtonStyle { ChunkyButtonStyle(fill: Palette.blue, edge: Palette.blueDeep) }
    static var disabledChunky: ChunkyButtonStyle {
        ChunkyButtonStyle(fill: Palette.track, edge: Palette.trackShadow, text: Palette.disabledText)
    }
}

/// Cada nivel tiene su color, tomado de la planta que crece: ámbar de
/// semilla, tierra de raíz, verde musgo de tronco y granada de fruto.
/// Todos dejan el texto blanco legible en los títulos grandes.
enum LevelStyle {
    static func fill(_ level: String) -> Color {
        switch level {
        case "raiz": Color(hex: 0x7A5634)
        case "tronco": Color(hex: 0x4E8A3A)
        case "fruto": Color(hex: 0xB52B57)
        default: Color(hex: 0xB8761A)
        }
    }

    static func edge(_ level: String) -> Color {
        switch level {
        case "raiz": Color(hex: 0x553A22)
        case "tronco": Color(hex: 0x376428)
        case "fruto": Color(hex: 0x861D3E)
        default: Color(hex: 0x8C5810)
        }
    }

    static func tint(_ level: String) -> Color { fill(level).opacity(0.12) }
}

/// Ícono de cada categoría (SF Symbols).
enum CategoryIcon {
    static func name(_ category: String) -> String {
        switch category {
        case "animo": "sun.max.fill"
        case "fortaleza": "mountain.2.fill"
        case "paz": "moon.stars.fill"
        case "refugio": "tent.fill"
        case "confianza": "signpost.right.fill"
        case "evangelio": "cross.fill"
        case "amor": "heart.fill"
        case "creador": "globe.americas.fill"
        case "vivir": "figure.walk"
        case "palabra": "text.book.closed.fill"
        case "alabanza": "music.note"
        case "esperanza": "sunrise.fill"
        default: "book.fill"
        }
    }
}
