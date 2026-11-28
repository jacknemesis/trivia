import Foundation
import StoreKit
import StoreKitTest
import Testing
@testable import TriBlia

/// Compras contra TriBlia.storekit, sin App Store Connect ni diálogos.
@MainActor @Suite(.serialized, .timeLimit(.minutes(1)))
struct PurchasesTests {
    let session: SKTestSession

    init() throws {
        session = try SKTestSession(configurationFileNamed: "TriBlia")
        session.resetToDefaultState()
        session.disableDialogs = true
        session.clearTransactions()
    }

    actor Reports {
        var jws: [String] = []
        func add(_ s: String) { jws.append(s) }
    }

    func makePurchases(_ reports: Reports = Reports(), deviceID: String = "ios-" + UUID().uuidString.lowercased()) -> Purchases {
        Purchases(deviceID: deviceID) { await reports.add($0) }
    }

    @Test func loadsThreePlansAndTrialEligibility() async throws {
        let p = makePurchases()
        await p.loadProducts()
        #expect(Set(p.products.keys) == Set(PlusPlan.allCases))
        #expect(p.products[.annual]?.freeTrialDays == 7)
        #expect(p.products[.monthly]?.freeTrialDays == nil)
        #expect(p.trialEligible == [.annual, .family])
        // StoreKit Testing lee mal Product.price con el simulador en español
        // (139.900 queda 139,9); el cálculo se prueba aparte, con el número real.
        #expect(p.products[.annual]?.monthlyEquivalent != nil)
        #expect(p.products[.monthly]?.monthlyEquivalent == nil)
    }

    @Test func monthlyEquivalentOfAnnualPrice() {
        let cop = Product.monthly(fromYearly: 139_900, currencyCode: "COP", locale: Locale(identifier: "es_CO"))
        #expect(cop.contains("11.658"), "\(cop)")
        let usd = Product.monthly(fromYearly: Decimal(string: "34.99")!, currencyCode: "USD", locale: Locale(identifier: "en_US"))
        #expect(usd == "$2.92", "\(usd)")
    }

    @Test func purchaseGivesPlusAndReportsTheTransaction() async throws {
        let reports = Reports()
        let uuid = UUID().uuidString.lowercased()
        let p = makePurchases(reports, deviceID: "ios-" + uuid)
        await p.loadProducts()
        #expect(!p.hasPlus)

        let outcome = try await p.purchase(.annual)
        #expect(outcome == .purchased)
        #expect(p.status?.plan == .annual)
        #expect(p.status?.familyShared == false)
        #expect(p.status?.inTrial == true)

        let sent = await reports.jws
        #expect(sent.count == 1)
        let payload = try #require(sent.first.flatMap(Self.payload))
        #expect(payload["productId"] as? String == PlusPlan.annual.productID)
        #expect((payload["appAccountToken"] as? String)?.lowercased() == uuid)
        // La prueba gratis ya no se puede volver a usar en el grupo.
        #expect(p.trialEligible.isEmpty)
    }

    @Test func expiredSubscriptionRemovesPlus() async throws {
        let p = makePurchases()
        await p.loadProducts()
        _ = try await p.purchase(.monthly)
        #expect(p.hasPlus)
        // Sin esto StoreKit renueva la suscripción en cuanto vence.
        let tx = try #require(await Self.latest(PlusPlan.monthly.productID))
        try await session.disableAutoRenewForTransaction(identifier: UInt(tx.id))
        try await session.expireSubscription(productIdentifier: PlusPlan.monthly.productID)
        #expect(await Self.eventually { await p.refresh(reportAll: false); return !p.hasPlus })
    }

    @Test func refundRemovesPlus() async throws {
        let p = makePurchases()
        await p.loadProducts()
        _ = try await p.purchase(.annual)
        let tx = try #require(await Self.latest(PlusPlan.annual.productID))
        try await session.refundTransaction(identifier: UInt(tx.id))
        #expect(await Self.eventually { await p.refresh(reportAll: false); return !p.hasPlus })
    }

    @Test func launchReportsCurrentEntitlementsAgain() async throws {
        let first = Reports()
        let p = makePurchases(first)
        await p.loadProducts()
        _ = try await p.purchase(.monthly)

        // Otro arranque (o la API estaba caída): se reenvía lo vigente.
        let again = Reports()
        let relaunch = makePurchases(again)
        await relaunch.refresh(reportAll: true)
        #expect(relaunch.status?.plan == .monthly)
        #expect(await again.jws.count == 1)
    }

    /// StoreKit aplica los cambios de la sesión de prueba con un poco de
    /// retraso: reintenta hasta 3 segundos.
    static func eventually(_ check: () async -> Bool) async -> Bool {
        for _ in 0..<30 {
            if await check() { return true }
            try? await Task.sleep(for: .milliseconds(100))
        }
        return false
    }

    static func latest(_ productID: String) async -> Transaction? {
        guard case .verified(let tx)? = await Transaction.latest(for: productID) else { return nil }
        return tx
    }

    static func payload(_ jws: String) -> [String: Any]? {
        let parts = jws.split(separator: ".")
        guard parts.count == 3 else { return nil }
        var b64 = parts[1].replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        b64 += String(repeating: "=", count: (4 - b64.count % 4) % 4)
        guard let data = Data(base64Encoded: b64) else { return nil }
        return try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }
}
