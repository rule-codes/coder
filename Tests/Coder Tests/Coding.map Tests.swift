#if Carrier && Map && Optic && Always && Either
    import Carrier
    import Coder
    import Either
    import Optic
    import Testing

    @Suite struct `Coding.map Tests` {
        private typealias Failure = `Optic Tests`.Failure

        private struct Meters: Carrier.`Protocol`, Equatable {
            var underlying: Int

            init(_ underlying: Int) { self.underlying = underlying }
        }

        private static func requireRound<C: Coding, Value: Equatable>(_ coder: C, _ value: Value, _ text: Substring) throws
        where C.Input == Substring, C.Buffer == Substring, C.Output == Value {
            var output: Substring = ""
            try coder.serialize(value, into: &output)
            #expect(output == text)
            var input = text
            #expect(try coder.parse(&input) == value)
            #expect(input.isEmpty)
        }

        @Test func `a mapped coder reads and prints the new value`() throws {
            let integer = `Optic Tests`.integer
            try Self.requireRound(integer.map(to: { Meters($0) }, from: { $0.underlying }), Meters(7), "7")
            try Self.requireRound(integer.map(representing: Meters.self), Meters(8), "8")
            let isomorphism = Optic<Int, Int, Meters, Meters>.Isomorphism(forward: { Meters($0) }, backward: { $0.underlying })
            try Self.requireRound(integer.map(isomorphism), Meters(9), "9")
        }

        @Test func `a mapping that refuses a value gives its failure, reading and printing`() throws {
            let small = `Optic Tests`.integer.map(
                to: { value throws(Failure) in
                    guard value < 10 else { throw .malformed }
                    return Meters(value)
                },
                from: { meters throws(Failure) in
                    guard meters.underlying < 10 else { throw .malformed }
                    return meters.underlying
                }
            )
            try Self.requireRound(small, Meters(6), "6")
            var input: Substring = "12"
            #expect(throws: Failure.malformed) { try small.parse(&input) }
            var output: Substring = ""
            #expect(throws: Failure.malformed) { try small.serialize(Meters(12), into: &output) }
            #expect(output.isEmpty)
        }

        @Test func `a witness maps the value its content reads`() throws {
            let coder = Coder.Witness<Substring, Meters, Substring, Failure>(
                { Meters($0) },
                from: { $0.underlying },
                content: { `Optic Tests`.integer }
            )
            try Self.requireRound(coder, Meters(5), "5")
        }

        @Test func `the unit coder reads and prints nothing`() {
            let coder = Always<Void>(()).coder(for: Substring.self, into: Substring.self)
            var input: Substring = "rest"
            coder.parse(&input)
            #expect(input == "rest")
            var output: Substring = ""
            coder.serialize((), into: &output)
            #expect(output.isEmpty)
        }

        @Test func `an either of coders is the coder it holds`() throws {
            typealias Block = Coder.Builder<Substring, Substring>
            let either = Either<Coder.Witness<Substring, Int, Substring, Failure>, Coder.Witness<Substring, Int, Substring, Failure>>
                .left(`Optic Tests`.integer)
            try Self.requireRound(either.coder(), 3, "3")
            try Self.requireRound(Block.buildExpression(either), 4, "4")
            try Self.requireRound(Block.buildBlock(`Optic Tests`.integer), 5, "5")
        }
    }
#endif
