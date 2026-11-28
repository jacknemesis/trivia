import Testing
@testable import TriBlia

struct GraderTests {
    let jn316 = "Porque de tal manera amó Dios al mundo, que ha dado á su Hijo unigénito, para que todo aquel que en él cree, no se pierda, mas tenga vida eterna."

    @Test func ignoresCaseAccentsAndPunctuation() {
        #expect(Grader.grade("todo lo puedo en cristo que me fortalece", answer: "Todo lo puedo en Cristo que me fortalece.").correct)
        #expect(Grader.grade("Jehova es mi pastor nada me faltara", answer: "Jehová es mi pastor; nada me faltará.").correct)
    }

    @Test func acceptsModernPreposition() {
        // RV1909 escribe «á»; quien escribe «a» acierta.
        #expect(Grader.grade("que ha dado a su Hijo", answer: "que ha dado á su Hijo").correct)
    }

    @Test func toleratesOneLetterTypoInLongWords() {
        let g = Grader.grade("Todo lo puedo en Cristo que me fortaleze", answer: "Todo lo puedo en Cristo que me fortalece.")
        #expect(g.correct)
        #expect(g.hadTypos)
    }

    @Test func shortVersesNeedEveryWord() {
        #expect(!Grader.grade("Orad sin parar", answer: "Orad sin cesar.").correct)
        #expect(!Grader.grade("Y lloró", answer: "Y lloró Jesús.").correct)
    }

    @Test func longVersesAllowOneMissingWordPerTen() {
        var words = jn316.split(separator: " ")
        words.remove(at: 3) // "manera"
        #expect(Grader.grade(words.joined(separator: " "), answer: jn316).correct)
        // 30 palabras: se permiten 3 errores; con 4 ya no.
        words.remove(at: 10)
        words.remove(at: 12)
        words.remove(at: 14)
        #expect(!Grader.grade(words.joined(separator: " "), answer: jn316).correct)
    }

    @Test func emptyInputFails() {
        #expect(!Grader.grade("", answer: "Orad sin cesar.").correct)
    }
}
