import SwiftUI

/// Cierre de la lección: Sara (la que celebra en el elenco) y Leo felices.
struct CelebrationView: View {
    let model: LessonModel
    let onContinue: () -> Void
    @Environment(PlayerProgress.self) private var progress
    @State private var shown = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 20)
            ZStack(alignment: .bottom) {
                Circle().fill(Palette.glow).frame(width: 280, height: 280).blur(radius: 50).opacity(0.35)
                HStack(alignment: .bottom, spacing: -36) {
                    CharacterAvatar(member: .sara, emotion: .feliz, size: 150)
                        .offset(x: shown ? 0 : -40).opacity(shown ? 1 : 0)
                    CharacterAvatar(member: .leo, emotion: .feliz, size: 220)
                        .scaleEffect(shown ? 1 : 0.7, anchor: .bottom)
                }
            }
            .frame(height: 260)

            Text("¡Lección completa!")
                .font(.tb(30, .black))
                .foregroundStyle(Palette.ink)
                .padding(.top, 16)
            Text("\(model.correctFirstTry) de \(model.gradedCount) correctas · mejor racha \(model.best)")
                .font(.tb(16, .bold))
                .foregroundStyle(Palette.muted)
                .padding(.top, 6)

            HStack(spacing: 10) {
                StatTile(label: "XP ganado", value: "+\(model.xpEarned)", color: Palette.fire, edge: Palette.fireDeep)
                StatTile(label: "En tu corazón", value: model.lesson.ref, color: Palette.green, edge: Palette.greenInk)
            }
            .padding(.top, 24)

            let days = progress.currentStreak()
            if days > 0 {
                Label(days == 1 ? "Empezaste tu racha: 1 día" : "Racha de \(days) días", systemImage: "flame.fill")
                    .font(.tb(16, .heavy))
                    .foregroundStyle(Palette.fireInk)
                    .padding(.top, 18)
            }

            Spacer(minLength: 20)
            Button("CONTINUAR", action: onContinue)
                .buttonStyle(.primary)
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 18)
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.6).delay(0.1)) { shown = true }
        }
        .sensoryFeedback(.success, trigger: shown)
    }
}

private struct StatTile: View {
    let label: String
    let value: String
    let color: Color
    let edge: Color

    var body: some View {
        VStack(spacing: 0) {
            Text(label)
                .font(.tb(13, .black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(color)
            Text(value)
                .font(.tb(20, .black))
                .foregroundStyle(edge)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(.white)
        }
        .clipShape(.rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(color, lineWidth: 2))
    }
}
