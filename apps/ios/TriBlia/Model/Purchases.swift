import Foundation
import Observation
import StoreKit

/// Los planes de TriBlia Plus. Los IDs son los de App Store Connect y los de
/// `billing.Products` en la API.
enum PlusPlan: String, CaseIterable, Sendable {
    case annual = "app.triblia.ios.plus.annual"
    case monthly = "app.triblia.ios.plus.monthly"
    case family = "app.triblia.ios.plus.family"

    var productID: String { rawValue }
    static var productIDs: [String] { allCases.map(\.productID) }

    var name: String {
        switch self {
        case .annual: "Anual"
        case .monthly: "Mensual"
        case .family: "Familiar"
        }
    }
}

/// Lo que el usuario tiene: el plan y hasta cuándo.
struct PlusStatus: Equatable, Sendable {
    let plan: PlusPlan
    let expiresAt: Date?
    let willRenew: Bool
    /// Lo recibe por Compartir en Familia, no lo compró.
    let familyShared: Bool
    /// Está en la prueba gratis: expiresAt es el fin de la prueba.
    var inTrial = false
}

/// TriBlia Plus con StoreKit 2.
///
/// - Lo que se desbloquea en el teléfono se decide con
///   `Transaction.currentEntitlements`, que StoreKit ya verificó: si la API se
///   cae, nadie pierde lo que pagó.
/// - Cada transacción se manda a la API (`POST /purchases`), que verifica la
///   firma de Apple y da lo que vive en el servidor. Si falla, se reenvía en
///   el próximo arranque, porque `currentEntitlements` las vuelve a traer.
@MainActor @Observable
final class Purchases {
    enum PurchaseOutcome: Equatable { case purchased, pending, cancelled }

    private(set) var products: [PlusPlan: Product] = [:]
    /// Planes cuya prueba gratis puede usar este Apple ID (Apple lo decide).
    private(set) var trialEligible: Set<PlusPlan> = []
    private(set) var status: PlusStatus?
    private(set) var loadError: String?

    var hasPlus: Bool { status != nil }

    /// Manda una transacción firmada (JWS) a la API.
    typealias Report = @Sendable (_ signedTransaction: String) async throws -> Void

    private let accountToken: UUID?
    private let report: Report
    private var updates: Task<Void, Never>?

    init(deviceID: String, report: @escaping Report) {
        accountToken = UUID(uuidString: String(deviceID.trimmingPrefix("ios-")))
        self.report = report
    }

    /// Arranca al abrir la app: escucha transacciones nuevas (renovaciones,
    /// compras en otro dispositivo, reembolsos) y calcula el estado.
    func start() async {
        if updates == nil {
            updates = Task { [weak self] in
                for await result in Transaction.updates {
                    await self?.handle(result)
                }
            }
        }
        await refresh(reportAll: true)
    }

    func loadProducts() async {
        guard products.isEmpty else { return }
        do {
            let found = try await Product.products(for: PlusPlan.productIDs)
            products = Dictionary(uniqueKeysWithValues: found.compactMap { p in PlusPlan(rawValue: p.id).map { ($0, p) } })
            await updateTrialEligibility()
            loadError = found.isEmpty ? "Los planes no están disponibles en este momento." : nil
        } catch {
            loadError = "No se pudieron cargar los planes. Revisa tu conexión y vuelve a intentar."
        }
    }

    /// Apple decide quién puede usar la prueba gratis: una vez por grupo de
    /// suscripción y Apple ID.
    func updateTrialEligibility() async {
        var eligible: Set<PlusPlan> = []
        for (plan, product) in products where product.freeTrialDays != nil {
            if await product.subscription?.isEligibleForIntroOffer == true { eligible.insert(plan) }
        }
        trialEligible = eligible
    }

    func purchase(_ plan: PlusPlan) async throws -> PurchaseOutcome {
        guard let product = products[plan] else { throw PurchaseError.unavailable }
        var options: Set<Product.PurchaseOption> = []
        if let accountToken { options.insert(.appAccountToken(accountToken)) }
        switch try await product.purchase(options: options) {
        case .success(let result):
            guard case .verified = result else { throw PurchaseError.unverified }
            await handle(result)
            return .purchased
        case .pending:
            return .pending
        case .userCancelled:
            return .cancelled
        @unknown default:
            return .cancelled
        }
    }

    /// Restaurar compras: casi nunca hace falta, porque `currentEntitlements`
    /// se actualiza solo, pero Apple pide el botón.
    func restore() async throws {
        try await AppStore.sync()
        await refresh(reportAll: true)
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = result else { return }
        await send(result)
        await transaction.finish()
        await refresh(reportAll: false)
        await updateTrialEligibility()
    }

    /// Recalcula el estado con lo vigente según StoreKit.
    func refresh(reportAll: Bool, now: Date = .now) async {
        var best: PlusStatus?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let tx) = result, let plan = PlusPlan(rawValue: tx.productID) else { continue }
            if reportAll { await send(result) }
            // currentEntitlements puede tardar en soltar una suscripción vencida
            // o reembolsada; el estado de la suscripción manda.
            let subscription = await tx.subscriptionStatus
            guard tx.revocationDate == nil, (tx.expirationDate ?? .distantFuture) > now,
                  subscription.map({ [.subscribed, .inGracePeriod].contains($0.state) }) ?? true else { continue }
            var willRenew = true
            if let subscription, case .verified(let info) = subscription.renewalInfo {
                willRenew = info.willAutoRenew
            }
            let candidate = PlusStatus(plan: plan, expiresAt: tx.expirationDate, willRenew: willRenew,
                                       familyShared: tx.ownershipType == .familyShared,
                                       inTrial: tx.offer?.paymentMode == .freeTrial)
            if (candidate.expiresAt ?? .distantFuture) > (best?.expiresAt ?? .distantPast) { best = candidate }
        }
        status = best
    }

    private func send(_ result: VerificationResult<Transaction>) async {
        do {
            try await report(result.jwsRepresentation)
        } catch {
            // Se reintenta en el próximo arranque con currentEntitlements.
        }
    }

    enum PurchaseError: LocalizedError {
        case unavailable, unverified

        var errorDescription: String? {
            switch self {
            case .unavailable: "Ese plan no está disponible en este momento."
            case .unverified: "El App Store no pudo confirmar la compra. Si se cobró, toca Restaurar compras."
            }
        }
    }
}

extension Product {
    /// Precio por mes de un plan anual, en la moneda de la tienda.
    var monthlyEquivalent: String? {
        guard let period = subscription?.subscriptionPeriod, period.unit == .year, period.value == 1 else { return nil }
        return Self.monthly(fromYearly: price, currencyCode: priceFormatStyle.currencyCode, locale: priceFormatStyle.locale)
    }

    static func monthly(fromYearly price: Decimal, currencyCode: String, locale: Locale) -> String {
        (price / 12).formatted(Decimal.FormatStyle.Currency(code: currencyCode, locale: locale))
    }

    /// Días de prueba gratis de la oferta introductoria, si la hay.
    var freeTrialDays: Int? {
        guard let offer = subscription?.introductoryOffer, offer.paymentMode == .freeTrial else { return nil }
        let p = offer.period
        return switch p.unit {
        case .day: p.value
        case .week: p.value * 7
        case .month: p.value * 30
        case .year: p.value * 365
        @unknown default: nil
        }
    }
}
