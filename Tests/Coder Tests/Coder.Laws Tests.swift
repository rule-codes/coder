import Coder
import Coder_Test_Support
import Testing

private struct Letter: Coder::Coder.Textual, Equatable {
    let character: Character

    init(coded text: String) throws(Coder::Coder.Refusal) {
        guard text.count == 1, let character = text.first else {
            throw Coder::Coder.Refusal(expected: "letter", text: text)
        }
        self.character = character
    }

    var coded: String { String(character) }
}

private enum Signal: Coder::Coder.Signal {
    case red
    case green
}

private enum Rank: Int, Coder::Coder.Ranked {
    case low
    case high
}

private enum Figure: Coder::Coder.Figure {
    case circle(radius: Double)
    case label(String, at: [Int])
    case weight(Int?)
    case nothing
}

private enum Absent: Swift::Error, Equatable {
    case absent
}

private typealias Number = Coder.Witness<Substring, Int, Substring, Absent>

private func number(_ value: Int) -> Number {
    Number(
        parse: { input throws(Absent) in
            guard input.hasPrefix("\(value).") else { throw .absent }
            input.removeFirst("\(value).".count)
            return value
        },
        serialize: { output, buffer in buffer += "\(output)." }
    )
}

@Suite struct `Coder.Laws Tests` {
    @Test func `a coder reads back what it writes`() {
        #expect(Coder::Coder.Laws.rereads(number(7), 7))
        #expect(!Coder::Coder.Laws.rereads(number(7), 8))
    }

    @Test func `the cases a notation names are different values`() {
        #expect(Coder::Coder.Laws.distinct(Signal.self))
        #expect(Coder::Coder.Laws.distinct(Rank.self))
        #expect(Coder::Coder.Laws.distinct(Figure.self))
    }

    @Test func `a textual value reads back from its text`() throws {
        #expect(Coder::Coder.Laws.rereads(try Letter(coded: "a")))
    }

    #if Checkpoint
        private typealias Block = Coder.Choice.Builder<Substring, Int, Substring, Absent>

        @Test(arguments: ["1.", "2.", "3.", ""] as [Substring])
        func `a folded count reads the same each time`(input: Substring) {
            let count = Coder.Choice.Balanced.Leaf(number(1))
            #expect(Coder::Coder.Laws.folds(count, absent: .absent, on: input))
        }

        @Test(arguments: ["1.", "2.", "3.", ""] as [Substring])
        func `a block offers the earlier alternative before the later one`(input: Substring) {
            #expect(Coder::Coder.Laws.orders(Block.self, number(1), number(2), absent: .absent, on: input))
        }
    #endif
}
