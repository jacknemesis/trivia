import Foundation

enum APIError: LocalizedError {
    case unreachable(URL)
    case status(Int, String?)

    var errorDescription: String? {
        switch self {
        case .unreachable(let url):
            "No hay conexión con la API en \(url.host() ?? url.absoluteString). Revisa que esté corriendo (make api) y vuelve a intentar."
        case .status(_, let message?):
            message
        case .status(let code, nil):
            "La API respondió con un error \(code)."
        }
    }
}

struct APIClient: Sendable {
    let baseURL: URL
    var session: URLSession = .shared

    static let shared = APIClient(
        baseURL: URL(string: Bundle.main.object(forInfoDictionaryKey: "TribliaAPIURL") as? String ?? "")
            ?? URL(string: "http://localhost:8080")!
    )

    func path(version: String = BibleVersions.default) async throws -> PathResponse {
        try await send(URLRequest(url: baseURL.appending(path: "v1/path").appending(queryItems: [.init(name: "version", value: version)])))
    }

    func lesson(verseID: String, version: String = BibleVersions.default) async throws -> Lesson {
        try await send(URLRequest(url: baseURL.appending(path: "v1/verses/\(verseID)/lesson").appending(queryItems: [.init(name: "version", value: version)])))
    }

    func placement(version: String) async throws -> Placement {
        try await send(URLRequest(url: baseURL.appending(path: "v1/placement").appending(queryItems: [.init(name: "version", value: version)])))
    }

    @discardableResult
    func review(user: String, verseID: String, correct: Bool) async throws -> MemoryView {
        var req = URLRequest(url: baseURL.appending(path: "v1/users/\(user)/reviews"))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(["verseId": AnyEncodable(verseID), "correct": AnyEncodable(correct)])
        return try await send(req)
    }

    /// Registra el token de APNs del dispositivo para que la API pueda
    /// mandarle notificaciones.
    @discardableResult
    func registerDevice(user: String, token: String, environment: String) async throws -> RegisteredDevice {
        var req = URLRequest(url: baseURL.appending(path: "v1/users/\(user)/devices/\(token)"))
        req.httpMethod = "PUT"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(["environment": environment])
        return try await send(req)
    }

    /// Manda una transacción firmada por Apple para que la API la verifique y
    /// guarde la suscripción.
    func reportPurchase(user: String, signedTransaction: String) async throws {
        var req = URLRequest(url: baseURL.appending(path: "v1/users/\(user)/purchases"))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(["signedTransaction": signedTransaction])
        let _: Entitlements = try await send(req)
    }

    private func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        var request = request
        request.timeoutInterval = 10
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.unreachable(baseURL)
        }
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(code) else {
            let message = try? JSONDecoder().decode([String: String].self, from: data)["error"]
            throw APIError.status(code, message)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

/// Respuesta de /entitlements y /purchases. La app solo necesita saber si la
/// API registró el plan; el detalle lo lee de StoreKit.
struct Entitlements: Decodable, Sendable {
    let plus: Bool
}

struct RegisteredDevice: Decodable, Sendable {
    let token: String
    let environment: String
}

/// Envoltura mínima para codificar un diccionario con valores mixtos.
private struct AnyEncodable: Encodable {
    let encodeValue: @Sendable (Encoder) throws -> Void
    init<T: Encodable & Sendable>(_ value: T) { encodeValue = { try value.encode(to: $0) } }
    func encode(to encoder: Encoder) throws { try encodeValue(encoder) }
}
