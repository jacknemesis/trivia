import SwiftUI

/// Carga la lección de un versículo desde la API y la presenta.
struct LessonScreen: View {
    let verse: PathVerse
    var api: APIClient = .shared
    @Environment(\.dismiss) private var dismiss
    @Environment(PlayerProgress.self) private var progress
    @State private var model: LessonModel?
    @State private var error: String?

    var body: some View {
        Group {
            if let model {
                LessonView(model: model, onExit: { dismiss() })
            } else if let error {
                LoadProblem(message: error, retry: { Task { await load() } }, close: { dismiss() })
            } else {
                VStack(spacing: 16) {
                    CharacterAvatar(member: .leo, emotion: .pensando, size: 160)
                    Text("Preparando \(verse.ref)…").font(.tb(17, .bold)).foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(.white)
        .task { await load() }
    }

    private func load() async {
        error = nil
        do {
            let loaded = LessonModel(lesson: try await api.lesson(verseID: verse.id, version: progress.activeVersion))
            #if DEBUG
            loaded.debugAutoplay()
            #endif
            model = loaded
        } catch {
            self.error = error.localizedDescription
        }
    }
}

struct LoadProblem: View {
    let message: String
    let retry: () -> Void
    var close: (() -> Void)?

    var body: some View {
        VStack(spacing: 18) {
            CharacterAvatar(member: .leo, emotion: .triste, size: 150)
            Text(message)
                .font(.tb(17, .bold))
                .foregroundStyle(Palette.inkSoft)
                .multilineTextAlignment(.center)
            Button("REINTENTAR", action: retry).buttonStyle(.primary)
            if let close {
                Button("Cerrar", action: close).font(.tb(16, .bold)).foregroundStyle(Palette.muted)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Lección jugable (propuesta 4): Leo grande arriba reacciona a cada
/// respuesta, la tarjeta con el ejercicio y la hoja inferior verde o roja.
struct LessonView: View {
    @Bindable var model: LessonModel
    var onExit: () -> Void

    @Environment(PlayerProgress.self) private var progress
    @FocusState private var typing: Bool
    @State private var finished = false

    var body: some View {
        ZStack(alignment: .bottom) {
            if model.phase == .done {
                CelebrationView(model: model, onContinue: onExit)
                    .transition(.opacity)
                    .task { await finish() }
            } else {
                play
            }
        }
        .background(.white)
        .animation(.spring(response: 0.3, dampingFraction: 0.9), value: model.phase)
        .onChange(of: model.phase) { _, new in
            switch new {
            case .correct: SoundPlayer.shared.play(.correct(combo: model.combo))
            case .wrong: SoundPlayer.shared.play(.error)
            default: break
            }
        }
        .onChange(of: model.selection) { _, new in
            if new != nil, model.phase == .answering { SoundPlayer.shared.play(.toque) }
        }
        .onChange(of: model.picked) { _, _ in
            if model.phase == .answering { SoundPlayer.shared.play(.toque) }
        }
        .sensoryFeedback(trigger: model.phase) { _, new -> SensoryFeedback? in
            switch new {
            case .correct: return model.justLit ? .impact(weight: .heavy) : .success
            case .wrong: return .error
            default: return nil
            }
        }
    }

    private var play: some View {
        VStack(spacing: 0) {
            TopBar(model: model, onExit: onExit)
            stage
                .frame(height: typing ? 120 : 250)
            ExerciseCard(exercise: model.current)
                .padding(.top, 8)
            answers
                .padding(.top, 14)
            Spacer(minLength: 12)
            checkButton
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 18)
        .overlay(alignment: .bottom) {
            if model.phase == .correct || model.phase == .wrong {
                FeedbackSheet(model: model)
                    .transition(.move(edge: .bottom))
                    .ignoresSafeArea(edges: .bottom)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: typing)
    }

    /// Leo con el resplandor detrás. En «¿dónde está?» se asoma Tomás, el
    /// escéptico del elenco.
    private var stage: some View {
        ZStack(alignment: .bottom) {
            Circle()
                .fill(model.onFire ? Palette.fire : Palette.glow)
                .frame(width: 240, height: 240)
                .blur(radius: 40)
                .opacity(model.onFire ? 0.4 : 0.28)
                .offset(y: -10)
            let skeptic = model.current.kind == .where && model.phase == .answering && !typing
            CharacterAvatar(member: .leo, emotion: model.emotion, size: typing ? 110 : (skeptic ? 190 : 220))
                .offset(x: skeptic ? 64 : 0)
            if skeptic {
                VStack(alignment: .leading, spacing: 2) {
                    Text("¿Y dónde dice eso?")
                        .font(.tb(14, .heavy))
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(.white, in: .rect(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Palette.line, lineWidth: 2))
                    CharacterAvatar(member: .tomas, emotion: .pensando, size: 104)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: model.current.kind)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var answers: some View {
        let ex = model.current
        switch ex.kind {
        case .fillChoice, .where:
            ChoiceGrid(model: model, options: ex.options ?? [], answer: ex.answer)
        case .order:
            OrderBoard(model: model, fragments: ex.fragments ?? [])
        case .firstLetters, .recall:
            TypedAnswer(text: $model.typed, focused: $typing, locked: model.phase != .answering)
        case .read, .unknown:
            EmptyView()
        }
    }

    private var checkButton: some View {
        let ready = model.canCheck
        let label = model.current.kind == .read ? "CONTINUAR" : "COMPROBAR"
        return Button(label) {
            typing = false
            model.check()
        }
        .buttonStyle(ready ? .primary : .disabledChunky)
        .disabled(!ready)
        .opacity(model.phase == .answering ? 1 : 0)
    }

    private func finish() async {
        guard !finished else { return }
        finished = true
        // Si hoy no había jugado, esta lección suma un día a la racha.
        let extendsStreak = !progress.playedToday()
        progress.finishLesson(verseID: model.lesson.verseId, xpEarned: model.xpEarned)
        SoundPlayer.shared.play(.leccionCompleta)
        if extendsStreak { SoundPlayer.shared.play(.racha, after: 1.8) }
        // El motor de repaso vive en la API; si no responde, el progreso local
        // ya quedó guardado y la lección no se pierde.
        for (verseID, correct) in model.verseResults {
            _ = try? await APIClient.shared.review(user: progress.deviceID, verseID: verseID, correct: correct)
        }
        // Tras la primera lección el aviso tiene sentido: hay un versículo
        // que repasar y la API puede avisar cuando toque.
        if progress.completed.count == 1 {
            await PushNotifications.requestPermission()
        }
    }
}

// MARK: - Barra superior

private struct TopBar: View {
    let model: LessonModel
    let onExit: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onExit) {
                Image(systemName: "xmark").font(.system(size: 18, weight: .bold))
            }
            .foregroundStyle(Palette.muted)
            .frame(width: 36, height: 36)
            .accessibilityLabel("Salir de la lección")

            HStack(spacing: 4) {
                ForEach(0..<model.total, id: \.self) { i in
                    Capsule()
                        .fill(i < model.answered ? (model.onFire ? Palette.fire : Palette.blue) : Palette.track)
                        .frame(height: 10)
                }
            }
            .animation(.easeOut(duration: 0.3), value: model.answered)
            .accessibilityElement()
            .accessibilityLabel("Ejercicio \(min(model.answered + 1, model.total)) de \(model.total)")

            if model.combo > 0 { StreakPill(combo: model.combo, onFire: model.onFire) }
        }
        .frame(height: 40)
        .padding(.top, 6)
    }
}

private struct StreakPill: View {
    let combo: Int
    let onFire: Bool
    @State private var pulse = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
            Text(combo == 1 ? "1 seguido" : "\(combo) seguidos").contentTransition(.numericText())
        }
        .font(.tb(13, .black))
        .foregroundStyle(onFire ? .white : Palette.fireInk)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(onFire ? Palette.fire : Palette.fireTint, in: .capsule)
        .shadow(color: onFire ? Palette.fire.opacity(0.45) : .clear, radius: 7, y: 4)
        .scaleEffect(pulse ? 1.08 : 1)
        .onChange(of: onFire, initial: true) { _, fire in
            guard fire, !reduceMotion else { pulse = false; return }
            withAnimation(.easeInOut(duration: 0.5).repeatForever()) { pulse = true }
        }
        .animation(.spring, value: combo)
    }
}

// MARK: - Tarjeta del ejercicio

private struct ExerciseCard: View {
    let exercise: Exercise

    private var title: String {
        let base = switch exercise.kind {
        case .read: "Versículo nuevo"
        case .fillChoice: "Completa el versículo"
        case .where: "¿Dónde está este versículo?"
        case .order: "Ordena el versículo"
        case .firstLetters: "Escríbelo con las primeras letras"
        case .recall: "Escríbelo de memoria"
        case .unknown: ""
        }
        return exercise.review ? "Repaso: \(base.prefix(1).lowercased())\(base.dropFirst())" : base
    }

    private var body1: String {
        switch exercise.kind {
        case .where: "«\(exercise.prompt)»"
        case .firstLetters: exercise.hint ?? exercise.prompt
        case .order, .recall: exercise.ref
        default: exercise.prompt
        }
    }

    private var footnote: String? {
        switch exercise.kind {
        case .where: "Elige la cita"
        case .order, .recall: nil
        default: exercise.ref
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.tb(13, .heavy)).foregroundStyle(Palette.muted)
                Text(body1)
                    .font(.tb(exercise.kind == .read ? 22 : 19, .heavy))
                    .foregroundStyle(Palette.ink)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .minimumScaleFactor(0.7)
                if let footnote {
                    Text(footnote).font(.tb(13, .heavy)).foregroundStyle(Palette.muted).padding(.top, 2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if exercise.kind == .read || exercise.kind == .fillChoice {
                Button {
                    let text = exercise.kind == .read ? exercise.answer : exercise.prompt.replacingOccurrences(of: "____", with: "…")
                    Speaker.shared.say("\(text) \(exercise.ref)")
                } label: {
                    Image(systemName: "speaker.wave.2.fill").font(.system(size: 17, weight: .bold))
                        .frame(width: 42, height: 42)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Palette.line, lineWidth: 2))
                }
                .foregroundStyle(Palette.ink)
                .accessibilityLabel("Escuchar el versículo")
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Palette.line, lineWidth: 2))
        .id(exercise.id)
        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
    }
}

// MARK: - Respuestas

private struct ChoiceGrid: View {
    @Bindable var model: LessonModel
    let options: [String]
    let answer: String

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(options, id: \.self) { option in
                let style = self.style(option)
                Button {
                    if model.phase == .answering { model.selection = option }
                } label: {
                    Text(option)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 6)
                }
                .buttonStyle(ChunkyButtonStyle(fill: style.bg, edge: style.border, text: style.fg, height: 58, depth: 3, border: style.border, font: .tb(16, .heavy), tracking: 0))
                .disabled(model.phase != .answering)
            }
        }
        .sensoryFeedback(.selection, trigger: model.selection)
    }

    private func style(_ option: String) -> (bg: Color, border: Color, fg: Color) {
        let checked = model.phase == .correct || model.phase == .wrong
        if checked && option == answer { return (Palette.greenTint, Palette.green, Palette.greenInk) }
        if checked && option == model.selection { return (Palette.redTint, Palette.red, Palette.redInk) }
        if checked { return (.white, Palette.line, Palette.faded) }
        if option == model.selection { return (Palette.blueTint, Palette.blue, Palette.blueInk) }
        return (.white, Palette.line, Palette.ink)
    }
}

private struct OrderBoard: View {
    @Bindable var model: LessonModel
    let fragments: [String]

    var body: some View {
        VStack(spacing: 18) {
            // Línea de respuesta
            FlowLayout(spacing: 8, lineSpacing: 10) {
                ForEach(model.picked, id: \.self) { i in
                    chip(i, placed: true)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
            .padding(.vertical, 6)
            .background(alignment: .top) {
                VStack(spacing: 46) {
                    ForEach(0..<2, id: \.self) { _ in Rectangle().fill(Palette.line).frame(height: 2) }
                }
                .padding(.top, 46)
            }

            // Banco de fragmentos
            FlowLayout(spacing: 8, lineSpacing: 10) {
                ForEach(fragments.indices, id: \.self) { i in
                    if model.picked.contains(i) {
                        Text(fragments[i]).font(.tb(16, .heavy)).padding(.horizontal, 12).frame(height: 44)
                            .foregroundStyle(.clear)
                            .background(Palette.track, in: .rect(cornerRadius: 12))
                    } else {
                        chip(i, placed: false)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .sensoryFeedback(.selection, trigger: model.picked)
    }

    private func chip(_ i: Int, placed: Bool) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { model.togglePick(i) }
        } label: {
            Text(fragments[i]).padding(.horizontal, 12)
        }
        .buttonStyle(ChunkyButtonStyle(fill: .white, edge: Palette.line, text: Palette.ink, height: 44, depth: 3, border: Palette.line, font: .tb(16, .heavy), tracking: 0))
        .fixedSize()
        .disabled(model.phase != .answering)
        .accessibilityHint(placed ? "Quitar de la respuesta" : "Agregar a la respuesta")
    }
}

private struct TypedAnswer: View {
    @Binding var text: String
    var focused: FocusState<Bool>.Binding
    let locked: Bool

    var body: some View {
        TextField("Escribe aquí el versículo", text: $text, axis: .vertical)
            .font(.tb(18, .bold))
            .foregroundStyle(Palette.ink)
            .lineLimit(3...7)
            .textInputAutocapitalization(.sentences)
            .autocorrectionDisabled()
            .focused(focused)
            .disabled(locked)
            .padding(14)
            .background(Palette.track.opacity(0.5), in: .rect(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(focused.wrappedValue ? Palette.blue : Palette.line, lineWidth: 2))
    }
}

// MARK: - Hoja de resultado

private struct FeedbackSheet: View {
    let model: LessonModel

    private var good: Bool { model.phase == .correct }

    private var colors: (bg: Color, accent: Color, edge: Color, text: Color) {
        if !good { return (Palette.redTint, Palette.red, Palette.redInk, Palette.redInk) }
        return model.onFire
            ? (Palette.fireTint, Palette.fire, Palette.fireDeep, Palette.fireDeep)
            : (Palette.greenTint, Palette.green, Palette.greenInk, Palette.greenInk)
    }

    private var title: String {
        if !good { return "Casi…" }
        if model.justLit { return "¡Leo está en llamas!" }
        return model.onFire ? "¡Imparable!" : "¡Correcto!"
    }

    private var subtitle: String {
        let ex = model.current
        if !good {
            return "Era «\(ex.answer)»." + (model.requeuedNow ? " Lo repasamos pronto." : "")
        }
        if model.lastGrade?.hadTypos == true { return "Ojo con la ortografía: «\(ex.answer)»" }
        if model.justLit { return "5 seguidos: desde ahora, XP doble" }
        return model.onFire ? "\(model.combo) seguidos · +\(model.lastGain) XP" : "+\(model.lastGain) XP"
    }

    var body: some View {
        let c = colors
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: good ? (model.onFire ? "flame.fill" : "checkmark") : "xmark")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(c.accent, in: .circle)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.tb(22, .black))
                    Text(subtitle).font(.tb(15, .bold)).fixedSize(horizontal: false, vertical: true).lineLimit(6)
                }
                .foregroundStyle(c.text)
            }
            Button(good ? "CONTINUAR" : "ENTENDIDO") { model.next() }
                .buttonStyle(ChunkyButtonStyle(fill: c.accent, edge: c.edge))
        }
        .padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 34)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(c.bg)
    }
}

// MARK: - Distribución en líneas

/// Coloca vistas de izquierda a derecha y salta de línea cuando no caben.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0, maxX: CGFloat = 0
        for s in subviews {
            let size = s.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += lineHeight + lineSpacing
                lineHeight = 0
            }
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
            lineHeight = max(lineHeight, size.height)
        }
        return CGSize(width: proposal.width ?? maxX, height: subviews.isEmpty ? 0 : y + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, lineHeight: CGFloat = 0
        for s in subviews {
            let size = s.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += lineHeight + lineSpacing
                lineHeight = 0
            }
            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}
