import SwiftUI

/// La prueba de ubicación: seis versículos de más fácil a más difícil, con
/// dos huecos cada uno. Se elige la palabra de cada hueco; un versículo
/// cuenta si los dos están bien. No muestra si acertaste: es para ubicarte,
/// no para calificarte.
struct PlacementView: View {
    let placement: Placement
    /// Al terminar: cuántos acertó y cuáles.
    let done: (_ correct: Int, _ known: [String]) -> Void
    /// "Saltar": se queda con lo que lleva.
    let skip: (_ correct: Int, _ known: [String]) -> Void

    @State private var index = 0
    @State private var picks: [String] = []
    @State private var known: [String] = []
    @State private var advancing = false

    private var item: PlacementItem { placement.items[index] }
    private var blankIndex: Int { picks.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                SegmentedProgress(total: placement.items.count, done: index)
                Button("Saltar") { skip(known.count, known) }
                    .font(.tb(15, .heavy))
                    .foregroundStyle(Palette.muted)
                    .frame(height: 44)
            }

            HStack(alignment: .bottom, spacing: 10) {
                CharacterAvatar(member: .leo, emotion: .pensando, size: 84)
                VStack(alignment: .leading, spacing: 2) {
                    Text("¿Te sabes este?").font(.tb(14, .heavy)).foregroundStyle(Palette.muted)
                    Text(item.ref).font(.tb(24, .black)).foregroundStyle(Palette.ink)
                }
                .padding(.bottom, 10)
            }

            VerseWithBlanks(prompt: item.prompt, picks: picks, current: advancing ? nil : blankIndex)
                .padding(.horizontal, 16).padding(.vertical, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Palette.line, lineWidth: 2))
                .id(item.id)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))

            Spacer(minLength: 0)

            if blankIndex < item.blanks.count {
                Text(item.blanks.count > 1 ? "Elige la palabra del hueco \(blankIndex + 1) de \(item.blanks.count)" : "Elige la palabra que falta")
                    .font(.tb(14, .heavy))
                    .foregroundStyle(Palette.muted)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(item.blanks[blankIndex].options, id: \.self) { option in
                        Button { pick(option) } label: {
                            Text(option).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 6)
                        }
                        .buttonStyle(ChunkyButtonStyle(fill: .white, edge: Palette.line, text: Palette.ink, height: 58, depth: 3, border: Palette.line, font: .tb(16, .heavy), tracking: 0))
                        .disabled(advancing)
                    }
                }
                .id("\(item.id)-\(blankIndex)")
            }

            Button("No me lo sé") { advance(knewIt: false) }
                .font(.tb(16, .heavy))
                .foregroundStyle(Palette.blue)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .disabled(advancing)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .sensoryFeedback(.selection, trigger: picks.count)
        #if DEBUG
        .onAppear { if DebugLaunch.placementPicks > 0 { debugPick(DebugLaunch.placementPicks) } }
        #endif
    }

    private func pick(_ option: String) {
        SoundPlayer.shared.play(.toque)
        picks.append(option)
        if picks.count == item.blanks.count {
            let right = zip(picks, item.blanks).allSatisfy { $0 == $1.answer }
            advance(knewIt: right)
        }
    }

    private func advance(knewIt: Bool) {
        if knewIt { known.append(item.verseId) }
        advancing = true
        Task {
            try? await Task.sleep(for: .milliseconds(picks.isEmpty ? 150 : 550))
            advancing = false
            if index + 1 >= placement.items.count {
                done(known.count, known)
                return
            }
            withAnimation(.snappy) {
                index += 1
                picks = []
            }
        }
    }

    #if DEBUG
    /// Para capturas: responde bien los primeros n huecos.
    private func debugPick(_ n: Int) {
        for _ in 0..<n where blankIndex < item.blanks.count { picks.append(item.blanks[blankIndex].answer) }
    }
    #endif
}

/// El versículo con sus huecos: lo elegido en azul y el hueco actual
/// marcado; los que faltan, en gris.
private struct VerseWithBlanks: View {
    let prompt: String
    let picks: [String]
    let current: Int?

    var body: some View {
        let parts = prompt.components(separatedBy: "____")
        var text = Text("")
        for (i, part) in parts.enumerated() {
            text = text + Text(part)
            guard i < parts.count - 1 else { break }
            if i < picks.count {
                text = text + Text(picks[i]).foregroundStyle(Palette.blue).underline(color: Palette.blue)
            } else {
                // El subrayado no se dibuja bajo espacios: el hueco son guiones bajos.
                text = text + Text("________").foregroundStyle(i == current ? Palette.blue : Palette.faded)
            }
        }
        return text
            .font(.tb(20, .heavy))
            .foregroundStyle(Palette.ink)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(prompt.replacingOccurrences(of: "____", with: "hueco"))
    }
}

/// Barra de avance en segmentos, uno por versículo.
private struct SegmentedProgress: View {
    let total: Int
    let done: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i < done ? Palette.green : i == done ? Palette.blue : Palette.track)
                    .frame(height: 12)
            }
        }
        .animation(.snappy, value: done)
        .accessibilityElement()
        .accessibilityLabel("Versículo \(min(done + 1, total)) de \(total)")
    }
}
