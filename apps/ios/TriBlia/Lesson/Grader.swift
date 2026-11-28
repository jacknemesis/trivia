import Foundation

/// Resultado de corregir una respuesta escrita.
struct TypedGrade: Equatable, Sendable {
    let correct: Bool
    /// Proporción de palabras correctas (0...1).
    let accuracy: Double
    /// Acertó, pero con alguna letra cambiada.
    let hadTypos: Bool
}

/// Corrige respuestas escritas sin castigar lo que no es memoria: mayúsculas,
/// tildes, puntuación y erratas de una letra en palabras largas. La
/// Reina-Valera 1909 escribe «á» como preposición; quien escribe «a» acierta.
enum Grader {
    static func words(_ text: String) -> [String] {
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es"))
        let cleaned = folded.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(cleaned).split(separator: " ").map(String.init)
    }

    /// Se permite un error de palabra por cada diez.
    static func grade(_ input: String, answer: String) -> TypedGrade {
        let got = words(input)
        let want = words(answer)
        guard !want.isEmpty else { return TypedGrade(correct: got.isEmpty, accuracy: 1, hadTypos: false) }
        let (distance, typos) = wordDistance(got, want)
        let allowed = want.count / 10
        let accuracy = max(0, 1 - Double(distance) / Double(want.count))
        return TypedGrade(correct: distance <= allowed, accuracy: accuracy, hadTypos: typos > 0)
    }

    static func sameText(_ a: String, _ b: String) -> Bool { words(a) == words(b) }

    /// Distancia de edición por palabras, donde una errata de una letra en
    /// una palabra de 5 o más letras cuenta como acierto.
    private static func wordDistance(_ a: [String], _ b: [String]) -> (distance: Int, typos: Int) {
        var dp = Array(repeating: Array(repeating: (d: 0, t: 0), count: b.count + 1), count: a.count + 1)
        for i in 0...a.count { dp[i][0] = (i, 0) }
        for j in 0...b.count { dp[0][j] = (j, 0) }
        guard !a.isEmpty, !b.isEmpty else { return (max(a.count, b.count), 0) }
        for i in 1...a.count {
            for j in 1...b.count {
                let exact = a[i - 1] == b[j - 1]
                let typo = !exact && b[j - 1].count >= 5 && charDistance(a[i - 1], b[j - 1]) <= 1
                let diag = dp[i - 1][j - 1]
                let sub = (exact || typo) ? (diag.d, diag.t + (typo ? 1 : 0)) : (diag.d + 1, diag.t)
                let del = (dp[i - 1][j].d + 1, dp[i - 1][j].t)
                let ins = (dp[i][j - 1].d + 1, dp[i][j - 1].t)
                dp[i][j] = [sub, del, ins].min { $0.0 < $1.0 }!
            }
        }
        let r = dp[a.count][b.count]
        return (r.d, r.t)
    }

    private static func charDistance(_ s: String, _ t: String) -> Int {
        let a = Array(s), b = Array(t)
        if a.isEmpty { return b.count }
        if b.isEmpty { return a.count }
        var prev = Array(0...b.count)
        for i in 1...a.count {
            var cur = [i] + Array(repeating: 0, count: b.count)
            for j in 1...b.count {
                cur[j] = min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1))
            }
            prev = cur
        }
        return prev[b.count]
    }
}
