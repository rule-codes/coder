import Coder
import Testing

private struct Letter: Coder::Coder.Textual, Equatable {
    enum Error: Swift::Error { case length }

    let character: Character

    init(coded text: String) throws(Coder::Coder.Refusal) {
        guard let character = text.first else { throw Coder::Coder.Refusal(expected: "letter", text: text) }
        guard text.count == 1 else { throw Coder::Coder.Refusal(expected: "letter", text: text, reason: Error.length) }
        self.character = character
    }

    var coded: String { String(character) }
}

@Suite struct `Coder.Textual Tests` {

    @Test func `a value reads back from the text it is coded as`() throws {
        #expect(try Letter(coded: "a").coded == "a")
    }

    @Test func `a refusal says what was expected, what was found and why`() {
        #expect(throws: Coder::Coder.Refusal(expected: "letter", found: #""""#)) { try Letter(coded: "") }
        #expect(throws: Coder::Coder.Refusal(expected: "letter", found: #""ab" (length)"#)) { try Letter(coded: "ab") }
    }
}
