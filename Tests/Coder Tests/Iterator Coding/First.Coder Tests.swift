#if IteratorLeaves && Pair && Skip && Map && Either
    import Coder
    import Either
    import Iterator
    import Parser
    import Serializer
    import Testing

    @Suite
    struct `First.Coder Tests` {

        @Test
        func `Element serializes the given element`() {
            var buffer = "a"
            Parser.First.Coder.Element<Characters, String>().serialize("b", into: &buffer)
            #expect(buffer == "ab")
        }

        @Test
        func `Element parses the first element`() throws(any Swift::Error) {
            var input = Characters("ab")
            #expect(try Parser.First.Coder.Element<Characters, String>().parse(&input) == "a")
            #expect(input.remainder == "b")
        }

        @Test
        func `Where refuses to serialize an element its predicate rejects`() {
            var buffer = ""
            #expect(
                throws: Parser.First.Coder.Where<Characters, String>.Failure.right(
                    .predicateFailed(expected: "letter")
                )
            ) {
                try Parser.First.Coder.Where<Characters, String>(expected: "letter", \.isLetter)
                    .serialize("1", into: &buffer)
            }
            #expect(buffer.isEmpty)
        }

        @Test
        func `a coder body lifts a literal and infers the leaves from the builder`()
            throws(any Swift::Error)
        {
            var buffer = ""
            try Framed().serialize("x", into: &buffer)
            #expect(buffer == "[x]")

            var input = Characters(buffer)
            #expect(try Framed().parse(&input) == "x")
            #expect(input.remainder.isEmpty)
        }

        @Test
        func `a coder body reports a literal mismatch through the array parser`() {
            var input = Characters("(x]")
            #expect(throws: Framed.Failure.self) {
                try Framed().parse(&input)
            }
        }
    }

    private struct Characters: Iterator.`Protocol` {
        var remainder: Substring

        init(_ text: String) {
            remainder = text[...]
        }
    }

    extension Characters {
        mutating func next() -> Character? {
            remainder.popFirst()
        }
    }

    private struct Framed: Coding {}

    extension Framed {
        typealias Failure = Either<
            Either<Parser.Literal<Characters>.Error, Parser.First.Error>,
            Parser.Literal<Characters>.Error
        >

        @Coder::Builder<Characters, String>
        var body:
            some Coding & Parsing<Characters, Character, Failure>
                & Serializing<Character, String, Failure>
        {
            Parser.First.Coder.Literal<Characters, String>(["["])
            Parser.First.Coder.Element()
            Parser.First.Coder.Literal<Characters, String>(["]"])
        }
    }
#endif
