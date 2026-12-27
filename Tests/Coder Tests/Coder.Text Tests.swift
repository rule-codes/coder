import Coder
import Testing

@Suite struct `Coder.Text Tests` {

    private struct Mismatch: Swift.Error {}

    private static func read(_ text: String) throws(Mismatch) -> Int {
        guard let value = Int(text) else { throw Mismatch() }
        return value
    }

    @Test
    func `a text keeps its spelling beside its value`() {
        let text = Coder.Text("007", read: Self.read)
        #expect(text.value == 7)
        #expect(text.text == "007")
        #expect(text.description == "007")
    }

    @Test
    func `a text that breaks its format has no value, and is kept`() {
        let text = Coder.Text("seven", read: Self.read)
        #expect(text.value == nil)
        #expect(text.text == "seven")
    }

    @Test
    func `a value gives its own text, and equal texts are equal`() {
        let text = Coder.Text(7) { (value: Int) in String(value) }
        #expect(text.text == "7")
        #expect(text == Coder.Text("7", read: Self.read))
        #expect(text != Coder.Text("007", read: Self.read))
    }

    @Test
    func `equal texts are one element of a set, whatever their values`() {
        let texts: Set = [Coder.Text("7", read: Self.read), Coder.Text(7) { (value: Int) in String(value) }, Coder.Text("007", read: Self.read)]
        #expect(texts.count == 2)
    }
}
