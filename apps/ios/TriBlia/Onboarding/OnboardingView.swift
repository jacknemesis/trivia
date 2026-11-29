import SwiftUI

/// La bienvenida: elegir versión de la Biblia, decidir si hacer la prueba de
/// ubicación ("¿en qué nivel estás?") y entrar al camino en ese nivel.
struct OnboardingView: View {
    var api: APIClient = .shared
    @Environment(PlayerProgress.self) private var progress

    enum Step: Equatable {
        case version
        case level
        case placement(Placement)
        /// correct es nil si no hizo la prueba.
        case result(level: String, correct: Int?, known: [String])

        static func == (a: Step, b: Step) -> Bool {
            switch (a, b) {
            case (.version, .version), (.level, .level): true
            case (.placement(let x), .placement(let y)): x.items == y.items
            case let (.result(l1, c1, k1), .result(l2, c2, k2)): l1 == l2 && c1 == c2 && k1 == k2
            default: false
            }
        }
    }

    @State private var step: Step = .version
    @State private var path: PathResponse?
    @State private var version = BibleVersions.default
    @State private var error: String?
    @State private var loadingPlacement = false

    var body: some View {
        Group {
            if let path {
                switch step {
                case .version:
                    VersionStep(versions: path.versions, selected: $version) { step = .level }
                case .level:
                    LevelStep(loading: loadingPlacement, takeTest: { Task { await startPlacement() } }, fromZero: {
                        step = .result(level: Levels.order[0], correct: nil, known: [])
                    }, back: { step = .version })
                case .placement(let placement):
                    PlacementView(placement: placement) { correct, known in
                        step = .result(level: Levels.placed(correct: correct), correct: correct, known: known)
                    } skip: { correct, known in
                        step = .result(level: Levels.placed(correct: correct), correct: correct, known: known)
                    }
                case .result(let level, let correct, let known):
                    PlacementResult(
                        level: level,
                        blurb: path.sections.first { $0.level == level }?.blurb ?? "",
                        correct: correct,
                        tested: correct.map { _ in 6 },
                        start: { finish(level: level, known: known) },
                        startFromZero: Levels.rank(level) > 0 ? { finish(level: Levels.order[0], known: known) } : nil
                    )
                }
            } else if let error {
                LoadProblem(message: error, retry: { Task { await load() } })
            } else {
                ProgressView().controlSize(.large).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .animation(.snappy, value: step)
        .background(.white)
        .task { await load() }
        .alert("No se pudo abrir la prueba", isPresented: Binding(get: { error != nil && path != nil }, set: { if !$0 { error = nil } })) {
            Button("Entendido", role: .cancel) {}
        } message: {
            Text(error ?? "")
        }
    }

    private func load() async {
        error = nil
        do {
            path = try await api.path()
        } catch {
            self.error = error.localizedDescription
        }
        #if DEBUG
        applyDebugStep()
        #endif
    }

    private func startPlacement() async {
        loadingPlacement = true
        defer { loadingPlacement = false }
        do {
            step = .placement(try await api.placement(version: version))
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func finish(level: String, known: [String]) {
        progress.finishOnboarding(version: version, level: level, known: known)
        let user = progress.deviceID
        // Lo que ya se sabe entra al motor de repaso como acertado.
        Task.detached {
            for id in known { _ = try? await APIClient.shared.review(user: user, verseID: id, correct: true) }
        }
    }

    #if DEBUG
    private func applyDebugStep() {
        switch DebugLaunch.onboardingStep {
        case "nivel": step = .level
        case "prueba": Task { await startPlacement() }
        case let s? where s.hasPrefix("resultado-"):
            let level = String(s.dropFirst("resultado-".count))
            step = .result(level: level, correct: [0, 3, 5, 6][Levels.rank(level)], known: ["juan-3-16"])
        default: break
        }
    }
    #endif
}

// MARK: - Versión

private struct VersionStep: View {
    let versions: [BibleVersion]
    @Binding var selected: String
    let next: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .bottom, spacing: 4) {
                        CharacterAvatar(member: .leo, emotion: .feliz, size: 116)
                        Text("Vas a memorizar palabra por palabra. Elige la versión en la que lees.")
                            .font(.tb(16, .bold))
                            .foregroundStyle(Palette.inkSoft)
                            .padding(14)
                            .background(Palette.track, in: .rect(cornerRadius: 16))
                            .padding(.bottom, 18)
                    }
                    Text("¿En qué versión lees la Biblia?")
                        .font(.tb(26, .black))
                        .foregroundStyle(Palette.ink)
                        .padding(.top, 4)
                    Text("Todas las lecciones salen en esa versión. La puedes cambiar después.")
                        .font(.tb(16, .bold))
                        .foregroundStyle(Palette.muted)
                        .padding(.bottom, 8)
                    ForEach(versions) { v in
                        VersionRow(version: v, selected: v.id == selected) { selected = v.id }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
            Button("CONTINUAR", action: next)
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
    }
}

private struct VersionRow: View {
    let version: BibleVersion
    let selected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: 12) {
                Text(version.short)
                    .font(.tb(15, .black))
                    .foregroundStyle(version.available ? Palette.blue : Palette.faded)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
                    .frame(width: 80, height: 44)
                    .background(version.available ? Palette.blueTint : Palette.track, in: .rect(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 2) {
                    Text(version.name)
                        .font(.tb(17, .black))
                        .foregroundStyle(version.available ? Palette.ink : Palette.disabledText)
                    Text(version.available ? version.license : "Muy pronto: estamos tramitando la licencia")
                        .font(.tb(14, .bold))
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                if version.available {
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(selected ? Palette.blue : Palette.faded)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(TileStyle(selected: selected))
        .disabled(!version.available)
        .accessibilityLabel(version.available ? version.name : "\(version.name), todavía no disponible")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

// MARK: - ¿En qué nivel estás?

private struct LevelStep: View {
    let loading: Bool
    let takeTest: () -> Void
    let fromZero: () -> Void
    let back: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button(action: back) {
                Image(systemName: "chevron.left").font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Palette.faded)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Volver")
            .padding(.leading, -12)

            Text("¿En qué nivel estás?")
                .font(.tb(26, .black))
                .foregroundStyle(Palette.ink)
            Text("El camino tiene cuatro niveles. Si ya te sabes versículos, la prueba te deja donde te toca.")
                .font(.tb(16, .bold))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                ForEach(Levels.order, id: \.self) { level in
                    VStack(spacing: 6) {
                        GrowthGlyph(level: level)
                            .frame(width: 52, height: 52)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(LevelStyle.fill(level), in: .rect(cornerRadius: 14))
                        Text(Levels.title(level)).font(.tb(14, .heavy)).foregroundStyle(Palette.inkSoft)
                    }
                }
            }
            .padding(.vertical, 8)

            Button(action: takeTest) {
                choice(title: "Hacer la prueba", detail: "Seis versículos, unos 2 minutos", icon: "checklist")
            }
            .buttonStyle(TileStyle(selected: false))
            .disabled(loading)
            .overlay(alignment: .trailing) { if loading { ProgressView().padding(.trailing, 16) } }

            Button(action: fromZero) {
                choice(title: "Empezar desde cero", detail: "Arrancas en Semilla, con los más conocidos", icon: "leaf")
            }
            .buttonStyle(TileStyle(selected: false))
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private func choice(title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Palette.blue)
                .frame(width: 44, height: 44)
                .background(Palette.blueTint, in: .rect(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.tb(17, .black)).foregroundStyle(Palette.ink)
                Text(detail).font(.tb(14, .bold)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Resultado

private struct PlacementResult: View {
    let level: String
    let blurb: String
    let correct: Int?
    /// Cuántos versículos tuvo la prueba; nil si no la hizo.
    let tested: Int?
    let start: () -> Void
    var startFromZero: (() -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            GrowthGlyph(level: level)
                .frame(width: 120, height: 120)
                .padding(24)
                .background(LevelStyle.fill(level), in: .rect(cornerRadius: 32))
                .background(LevelStyle.edge(level), in: RoundedRectangle(cornerRadius: 32).offset(y: 6))
                .scaleEffect(grown || reduceMotion ? 1 : 0.6)
                .opacity(grown || reduceMotion ? 1 : 0)
            Text("Empiezas en \(Levels.title(level))")
                .font(.tb(28, .black))
                .foregroundStyle(Palette.ink)
                .padding(.top, 12)
            Text(blurb)
                .font(.tb(17, .bold))
                .foregroundStyle(Palette.inkSoft)
            if let tested, let correct {
                Text(correct > 0
                     ? "Acertaste \(correct) de \(tested). Los que ya te sabes quedan para repaso."
                     : "Acertaste 0 de \(tested). Empezamos por los más conocidos.")
                    .font(.tb(15, .bold))
                    .foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            Spacer()
            Button("EMPEZAR", action: start).buttonStyle(.primary)
            if let startFromZero {
                Button("Prefiero empezar en Semilla", action: startFromZero)
                    .font(.tb(16, .heavy))
                    .foregroundStyle(Palette.blue)
                    .frame(height: 44)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .sensoryFeedback(.success, trigger: grown)
        .onAppear {
            SoundPlayer.shared.play(.nivel)
            withAnimation(.spring(duration: 0.6, bounce: 0.4).delay(0.1)) { grown = true }
        }
    }
}
