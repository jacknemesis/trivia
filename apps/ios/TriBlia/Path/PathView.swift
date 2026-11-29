import SwiftUI

/// El camino: niveles → categorías → un nodo por versículo. Siempre hay un
/// único nodo encendido, el siguiente paso (ficha 2). Los bonus cierran cada
/// unidad con un nodo más chico.
struct PathView: View {
    var api: APIClient = .shared
    @Environment(PlayerProgress.self) private var progress
    @State private var path: PathResponse?
    @State private var error: String?
    @State private var playing: PathVerse?
    @State private var plusPlacement: PlusPlacement?

    private var startLevel: String { progress.startLevel ?? Levels.order[0] }

    private var currentID: String? {
        path.flatMap { PathPlan.currentID($0.orderedVerses, completed: progress.completed, startLevel: startLevel) }
    }

    var body: some View {
        ZStack(alignment: .top) {
            if let path {
                trail(path)
            } else if let error {
                LoadProblem(message: error, retry: { Task { await load() } })
            } else {
                ProgressView().controlSize(.large).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            StatsBar(progress: progress, openPlus: PlusFeature.enabled ? { plusPlacement = PlusPlacement(id: "settings") } : nil)
        }
        .background(.white)
        .task { await load() }
        .fullScreenCover(item: $playing) { verse in
            LessonScreen(verse: verse).environment(progress)
        }
        .sheet(item: $plusPlacement) { p in
            PlusView(placement: p.id)
        }
    }

    private func load() async {
        error = nil
        do { path = try await api.path(version: progress.activeVersion) } catch { self.error = error.localizedDescription }
        #if DEBUG
        if let placement = DebugLaunch.paywall { plusPlacement = PlusPlacement(id: placement) }
        if let id = DebugLaunch.openVerse, let verse = path?.orderedVerses.first(where: { $0.id == id }) {
            playing = verse
        }
        #endif
    }

    private func trail(_ path: PathResponse) -> some View {
        let indexByID = Dictionary(uniqueKeysWithValues: path.orderedVerses.enumerated().map { ($1.id, $0) })
        return ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(path.sections) { section in
                        SectionBanner(section: section, isStart: section.level == startLevel && Levels.rank(startLevel) > 0)
                            .padding(.top, 28)
                            .id(section.level)
                        ForEach(section.units) { unit in
                            UnitHeader(unit: unit, level: section.level, learned: unit.verses.count { progress.completed.contains($0.id) })
                                .padding(.top, 26)
                                .padding(.bottom, 6)
                            ForEach(unit.verses) { verse in
                                let i = indexByID[verse.id] ?? 0
                                PathNode(
                                    verse: verse,
                                    state: state(of: verse),
                                    swing: sin(Double(i) * 0.9) * 72,
                                    play: { playing = verse }
                                )
                                .id(verse.id)
                            }
                        }
                    }
                    Text("\(path.translation.name) · \(path.translation.license)")
                        .font(.tb(13, .bold))
                        .foregroundStyle(Palette.faded)
                        .padding(.vertical, 40)
                }
                .padding(.horizontal, 18)
            }
            .contentMargins(.top, 64, for: .scrollContent)
            .task(id: path.orderedVerses.count) {
                if let currentID { proxy.scrollTo(currentID, anchor: .center) }
            }
        }
    }

    private func state(of verse: PathVerse) -> PathPlan.NodeState {
        PathPlan.state(of: verse, currentID: currentID, completed: progress.completed, startLevel: startLevel)
    }
}

private struct PlusPlacement: Identifiable {
    let id: String
}

private struct StatsBar: View {
    let progress: PlayerProgress
    /// Abre TriBlia Plus; nil mientras Plus está apagado.
    var openPlus: (() -> Void)?
    @Environment(Purchases.self) private var purchases

    var body: some View {
        HStack {
            Text("TriBlia")
                .font(.tb(22, .black))
                .foregroundStyle(Palette.ink)
            Spacer()
            if let openPlus {
                Button(action: openPlus) {
                    Text("Plus")
                        .font(.tb(16, .black))
                        .foregroundStyle(purchases.hasPlus ? .white : Palette.blue)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(purchases.hasPlus ? Palette.blue : .clear, in: .capsule)
                        .glassEffect(.regular, in: .capsule)
                }
                .accessibilityLabel(purchases.hasPlus ? "TriBlia Plus activo" : "TriBlia Plus")
            }
            HStack(spacing: 14) {
                let days = progress.currentStreak()
                Label("\(days)", systemImage: "flame.fill")
                    .foregroundStyle(progress.playedToday() ? Palette.fire : Palette.faded)
                    .accessibilityLabel("Racha de \(days) días")
                Label("\(progress.xp)", systemImage: "bolt.fill")
                    .foregroundStyle(Palette.blue)
                    .accessibilityLabel("\(progress.xp) XP")
            }
            .font(.tb(16, .black))
            .labelStyle(.titleAndIcon)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .glassEffect(.regular, in: .capsule)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 6)
        .background(alignment: .top) {
            LinearGradient(stops: [.init(color: .white, location: 0.6), .init(color: .white.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .top)
        }
    }
}

/// El título de cada nivel, con su color y la planta en su etapa.
private struct SectionBanner: View {
    let section: PathSection
    /// Aquí te dejó la prueba de ubicación.
    var isStart = false

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(isStart ? "Nivel \(section.id), aquí empiezas" : "Nivel \(section.id)")
                    .font(.tb(14, .heavy)).opacity(0.85)
                Text(section.title).font(.tb(24, .black))
                Text(section.blurb).font(.tb(14, .bold)).opacity(0.9)
            }
            Spacer(minLength: 0)
            GrowthGlyph(level: section.level)
                .frame(width: 64, height: 64)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 18).padding(.trailing, 12).padding(.vertical, 14)
        .background(LevelStyle.fill(section.level), in: .rect(cornerRadius: 18))
        .background(LevelStyle.edge(section.level), in: RoundedRectangle(cornerRadius: 18).offset(y: 4))
        .accessibilityElement(children: .combine)
    }
}

/// Cabecera de una unidad: la categoría y cuántos de sus versículos llevas.
private struct UnitHeader: View {
    let unit: PathUnit
    let level: String
    let learned: Int

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: CategoryIcon.name(unit.category))
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(LevelStyle.fill(level))
                .frame(width: 34, height: 34)
                .background(LevelStyle.tint(level), in: .circle)
            Text(unit.title)
                .font(.tb(17, .black))
                .foregroundStyle(Palette.ink)
            Spacer(minLength: 8)
            Text("\(learned) de \(unit.verses.count)")
                .font(.tb(14, .heavy))
                .foregroundStyle(learned == unit.verses.count ? Palette.greenInk : Palette.muted)
                .monospacedDigit()
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(unit.title): \(learned) de \(unit.verses.count) aprendidos")
    }
}

struct PathNode: View {
    typealias State = PathPlan.NodeState

    let verse: PathVerse
    let state: State
    let swing: Double
    let play: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @SwiftUI.State private var pulse = false

    private var colors: (fill: Color, edge: Color, icon: Color) {
        switch state {
        case .done: (Palette.green, Palette.greenInk, .white)
        case .current: (Palette.fire, Palette.fireDeep, .white)
        case .open: verse.bonus ? (Palette.fireTint, Palette.glow, Palette.fireInk) : (Palette.blueTint, Palette.blue, Palette.blue)
        case .locked: verse.bonus ? (Palette.fireTint, Color(hex: 0xF6D9BF), Color(hex: 0xE8B48A)) : (Palette.track, Palette.trackShadow, Palette.faded)
        }
    }

    private var size: CGFloat { verse.bonus ? 56 : 72 }

    var body: some View {
        let c = colors
        VStack(spacing: 6) {
            if state == .current {
                Text("Empezar")
                    .font(.tb(15, .black))
                    .foregroundStyle(Palette.fire)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(.white, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.line, lineWidth: 2))
                    .offset(y: pulse ? -4 : 0)
            }
            Button(action: play) {
                Image(systemName: icon)
                    .font(.system(size: verse.bonus ? 22 : 28, weight: .black))
                    .foregroundStyle(c.icon)
            }
            .buttonStyle(NodeButtonStyle(fill: c.fill, edge: c.edge, size: size))
            .disabled(state == .locked)
            .padding(.bottom, 6)
            .overlay {
                if state == .current {
                    Circle().strokeBorder(Palette.fire.opacity(0.35), lineWidth: 6)
                        .frame(width: size + 20, height: size + 20)
                        .scaleEffect(pulse ? 1.08 : 1)
                        .allowsHitTesting(false)
                }
            }
            Text(verse.bonus ? "Bonus: \(verse.ref)" : verse.ref)
                .font(.tb(13, .heavy))
                .foregroundStyle(state == .locked ? Palette.faded : verse.bonus ? Palette.fireInk : Palette.inkSoft)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .offset(x: swing)
        .overlay(alignment: swing > 0 ? .leading : .trailing) {
            if state == .current {
                CharacterAvatar(member: .leo, emotion: .orgulloso, size: 96)
                    .offset(x: swing > 0 ? 8 : -8, y: 14)
            }
        }
        .onAppear {
            guard state == .current, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever()) { pulse = true }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibility)
        .accessibilityAddTraits(state == .locked ? [] : .isButton)
    }

    private var icon: String {
        switch state {
        case .done: "checkmark"
        case .current, .open: verse.bonus ? "sparkle" : "book.fill"
        case .locked: verse.bonus ? "sparkle" : "lock.fill"
        }
    }

    private var accessibility: String {
        let name = verse.bonus ? "Bonus, \(verse.ref)" : verse.ref
        return switch state {
        case .done: "\(name), aprendido. Toca para repasar."
        case .current: "\(name), siguiente lección."
        case .open: "\(name), disponible."
        case .locked: "\(name), bloqueado."
        }
    }
}

private struct NodeButtonStyle: ButtonStyle {
    let fill: Color
    let edge: Color
    var size: CGFloat = 72

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .frame(width: size, height: size)
            .background(fill, in: .circle)
            .background(edge, in: Circle().offset(y: pressed ? 0 : 6))
            .offset(y: pressed ? 6 : 0)
            .animation(.spring(duration: 0.15), value: pressed)
    }
}
