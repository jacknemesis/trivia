import StoreKit
import SwiftUI

/// Interruptor y enlaces de TriBlia Plus, leídos de Info.plist (project.yml).
enum PlusFeature {
    /// Apagado hasta que la retención a 7 días esté estable (primero el
    /// hábito). En Debug se enciende con `-tribliaPlus YES`.
    static var enabled: Bool {
        #if DEBUG
        if DebugLaunch.plus { return true }
        #endif
        return infoBool("TribliaPlusEnabled")
    }

    static var termsURL: URL? { infoURL("TribliaTermsURL") }
    static var privacyURL: URL? { infoURL("TribliaPrivacyURL") }

    private static func infoBool(_ key: String) -> Bool {
        switch Bundle.main.object(forInfoDictionaryKey: key) {
        case let b as Bool: b
        case let s as String: ["yes", "true", "1"].contains(s.lowercased())
        default: false
        }
    }

    private static func infoURL(_ key: String) -> URL? {
        (Bundle.main.object(forInfoDictionaryKey: key) as? String).flatMap { $0.isEmpty ? nil : URL(string: $0) }
    }
}

/// La pantalla de TriBlia Plus: la oferta si no lo tiene, su plan si lo tiene.
struct PlusView: View {
    /// Desde dónde se abrió (settings, lesson_end, weak_verses…), para medir.
    var placement = "settings"
    @Environment(Purchases.self) private var purchases
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let status = purchases.status {
                PlusStatusView(status: status, close: { dismiss() })
                    .transition(.opacity)
            } else {
                PaywallView(close: { dismiss() })
            }
        }
        .animation(.easeInOut(duration: 0.25), value: purchases.hasPlus)
        .background(.white)
    }
}

// MARK: - Oferta

struct PaywallView: View {
    let close: () -> Void
    @Environment(Purchases.self) private var purchases
    @State private var selected: PlusPlan = .annual
    @State private var buying = false
    @State private var message: Message?

    private struct Message: Equatable {
        var text: String
        var isError: Bool
    }

    private var product: Product? { purchases.products[selected] }
    private var trialDays: Int? {
        purchases.trialEligible.contains(selected) ? product?.freeTrialDays : nil
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar(close: close) {
                Button("Restaurar") { Task { await restore() } }
                    .font(.tb(16, .bold))
                    .foregroundStyle(Palette.muted)
                    .disabled(buying)
            }
            ScrollView {
                VStack(spacing: 0) {
                    CharacterAvatar(member: .leo, emotion: .orgulloso, size: 104)
                    Text("Memoriza más con TriBlia Plus")
                        .font(.tb(26, .black))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                    Text("El camino sigue gratis. Plus te suma:")
                        .font(.tb(16, .bold))
                        .foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)

                    VStack(alignment: .leading, spacing: 12) {
                        Benefit(symbol: "arrow.triangle.2.circlepath", color: Palette.blue,
                                title: "Repaso de tus versículos débiles",
                                detail: "Vuelves justo a los que se te están olvidando.")
                        Benefit(symbol: "books.vertical.fill", color: Palette.blue,
                                title: "Más versiones de la Biblia",
                                detail: "Memoriza en la versión que lees.")
                        Benefit(symbol: "headphones", color: Palette.blue,
                                title: "Modo audio",
                                detail: "Escucha y recita sin mirar la pantalla.")
                        Benefit(symbol: "flame.fill", color: Palette.fire,
                                title: "Protectores que se recargan",
                                detail: "Tus dos protectores de racha, siempre listos.")
                    }
                    .padding(.top, 18)

                    plans.padding(.top, 22)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            footer
        }
        .task { await purchases.loadProducts() }
        .sensoryFeedback(.selection, trigger: selected)
    }

    @ViewBuilder private var plans: some View {
        if purchases.products.isEmpty {
            if let error = purchases.loadError {
                VStack(spacing: 12) {
                    Text(error)
                        .font(.tb(15, .bold))
                        .foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                    Button("REINTENTAR") { Task { await purchases.loadProducts() } }
                        .buttonStyle(.primary)
                }
            } else {
                ProgressView().controlSize(.large).frame(height: 160)
            }
        } else {
            VStack(spacing: 12) {
                ForEach(PlusPlan.allCases, id: \.self) { plan in
                    if let product = purchases.products[plan] {
                        PlanRow(
                            plan: plan,
                            product: product,
                            trialDays: purchases.trialEligible.contains(plan) ? product.freeTrialDays : nil,
                            selected: plan == selected,
                            select: { selected = plan }
                        )
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            if let message {
                Text(message.text)
                    .font(.tb(14, .bold))
                    .foregroundStyle(message.isError ? Palette.redInk : Palette.greenInk)
                    .multilineTextAlignment(.center)
            }
            Button {
                Task { await buy() }
            } label: {
                if buying {
                    ProgressView().tint(.white)
                } else {
                    Text(trialDays.map { "EMPEZAR \($0) DÍAS GRATIS" } ?? "SUSCRIBIRME")
                }
            }
            .buttonStyle(product == nil ? .disabledChunky : .primary)
            .disabled(product == nil || buying)

            if let product {
                Text(terms(for: product))
                    .font(.tb(13, .semibold))
                    .foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 18) {
                if let url = PlusFeature.termsURL { Link("Términos de uso", destination: url) }
                if let url = PlusFeature.privacyURL { Link("Privacidad", destination: url) }
            }
            .font(.tb(13, .heavy))
            .foregroundStyle(Palette.inkSoft)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.white)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func terms(for product: Product) -> String {
        let period = product.subscription?.subscriptionPeriod.unit == .month ? "cada mes" : "al año"
        let price = "\(product.displayPrice) \(period)"
        let renew = "Se renueva solo; cancela cuando quieras en los ajustes de Apple."
        if let days = trialDays {
            return "Gratis por \(days) días; luego \(price). \(renew)"
        }
        return "\(price.prefix(1).uppercased())\(price.dropFirst()). \(renew)"
    }

    private func buy() async {
        buying = true
        message = nil
        defer { buying = false }
        do {
            switch try await purchases.purchase(selected) {
            case .purchased: SoundPlayer.shared.play(.recompensa) // PlusView pasa a mostrar el plan.
            case .pending: message = Message(text: "Tu compra quedó pendiente de aprobación. Plus se activa en cuanto se confirme.", isError: false)
            case .cancelled: break
            }
        } catch {
            message = Message(text: error.localizedDescription, isError: true)
        }
    }

    private func restore() async {
        buying = true
        message = nil
        defer { buying = false }
        do {
            try await purchases.restore()
            if !purchases.hasPlus {
                message = Message(text: "No encontramos una suscripción activa en tu cuenta de Apple.", isError: false)
            }
        } catch {
            message = Message(text: "No se pudo restaurar. Revisa tu conexión y vuelve a intentar.", isError: true)
        }
    }
}

private struct Benefit: View {
    let symbol: String
    let color: Color
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(color.opacity(0.12), in: .rect(cornerRadius: 11))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.tb(17, .heavy)).foregroundStyle(Palette.ink)
                Text(detail).font(.tb(14, .bold)).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Un plan como baldosa con relieve, igual que los botones de la app: el
/// elegido se pinta de azul.
private struct PlanRow: View {
    let plan: PlusPlan
    let product: Product
    let trialDays: Int?
    let selected: Bool
    let select: () -> Void

    private var detail: String {
        switch plan {
        case .annual: product.monthlyEquivalent.map { "Sale a \($0) al mes" } ?? "Se cobra una vez al año"
        case .monthly: "Se cobra cada mes"
        case .family: "Hasta 6 personas de tu familia"
        }
    }

    private var period: String { plan == .monthly ? "/mes" : "/año" }

    var body: some View {
        Button(action: select) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(selected ? Palette.blue : Palette.faded)
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.name).font(.tb(18, .black)).foregroundStyle(Palette.ink)
                    Text(detail).font(.tb(14, .bold)).foregroundStyle(Palette.muted)
                    if let trialDays {
                        Text("\(trialDays) días gratis").font(.tb(14, .heavy)).foregroundStyle(Palette.greenInk)
                    }
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(product.displayPrice).font(.tb(17, .black)).foregroundStyle(Palette.ink)
                    Text(period).font(.tb(13, .bold)).foregroundStyle(Palette.muted)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(TileStyle(selected: selected))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct TileStyle: ButtonStyle {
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

// MARK: - Plan activo

struct PlusStatusView: View {
    let status: PlusStatus
    let close: () -> Void
    @Environment(Purchases.self) private var purchases
    @State private var managing = false
    @State private var restoring = false

    private var summary: String {
        if status.familyShared { return "Te lo comparte tu familia." }
        guard let date = status.expiresAt?.formatted(.dateTime.day().month(.wide).year()) else {
            return "Plan \(status.plan.name.lowercased())."
        }
        if status.inTrial {
            return status.willRenew
                ? "Prueba gratis hasta el \(date). Luego sigue el plan \(status.plan.name.lowercased())."
                : "Prueba gratis hasta el \(date). No se renovará."
        }
        return status.willRenew
            ? "Plan \(status.plan.name.lowercased()). Se renueva el \(date)."
            : "Plan \(status.plan.name.lowercased()). Termina el \(date) y no se renovará."
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar(close: close) { EmptyView() }
            content.padding(.horizontal, 20)
        }
        .manageSubscriptionsSheet(isPresented: $managing)
        .onChange(of: managing) { _, open in
            if !open { Task { await purchases.refresh(reportAll: false) } }
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 12)
            CharacterAvatar(member: .leo, emotion: .feliz, size: 180)
            Text("Tienes TriBlia Plus")
                .font(.tb(28, .black))
                .foregroundStyle(Palette.ink)
                .padding(.top, 8)
            Text(summary)
                .font(.tb(16, .bold))
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
                .padding(.top, 6)
            Spacer(minLength: 24)
            VStack(spacing: 14) {
                if !status.familyShared {
                    Button("ADMINISTRAR SUSCRIPCIÓN") { managing = true }
                        .buttonStyle(ChunkyButtonStyle(fill: .white, edge: Palette.trackShadow, text: Palette.blue, border: Palette.line))
                }
                Button(restoring ? "Restaurando…" : "Restaurar compras") {
                    Task {
                        restoring = true
                        try? await purchases.restore()
                        restoring = false
                    }
                }
                .font(.tb(15, .bold))
                .foregroundStyle(Palette.muted)
                .disabled(restoring)
            }
            .padding(.bottom, 12)
        }
    }
}

private struct TopBar<Trailing: View>: View {
    let close: () -> Void
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack {
            Button(action: close) {
                Image(systemName: "xmark").font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Palette.faded)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Cerrar")
            Spacer()
            trailing.padding(.trailing, 12)
        }
        .padding(.horizontal, 8)
    }
}
