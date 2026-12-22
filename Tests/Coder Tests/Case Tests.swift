#if Optic && Pair && Skip
    import Coder
    import Testing

    @Suite struct `Case Tests` {
        typealias Failure = `Optic Tests`.Failure

        enum Span: Equatable {
            case range(Int, Int)
            case box(Int, Int, Int)
            case tile(Int, String, Int, String)
        }

        static var range: Optic<Span, Span, (Int, Int), (Int, Int)>.Prism {
            .init(embed: Span.range, extract: { if case .range(let a, let b) = $0 { (a, b) } else { nil } })
        }
        static var box: Optic<Span, Span, (Int, Int, Int), (Int, Int, Int)>.Prism {
            .init(embed: Span.box, extract: { if case .box(let a, let b, let c) = $0 { (a, b, c) } else { nil } })
        }
        static var tile: Optic<Span, Span, (Int, String, Int, String), (Int, String, Int, String)>.Prism {
            .init(embed: Span.tile, extract: { if case .tile(let a, let b, let c, let d) = $0 { (a, b, c, d) } else { nil } })
        }

        static func round(_ value: Span, _ text: Substring, _ coder: some Coding & Parsing<Substring, Span, Failure> & Serializing<Span, Substring, Failure>) throws {
            var output: Substring = ""
            try coder.serialize(value, into: &output)
            #expect(output == text)
            var input = text
            #expect(try coder.parse(&input) == value)
            #expect(input.isEmpty)
        }

        @Test func `a case of two values reads and prints its parts as one tuple`() throws {
            let coder = Optic.Case.Coder(Self.range, .init(Self.range), absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.marker("-")
                `Optic Tests`.integer
            }
            try Self.round(.range(2, 9), "2-9", coder)
        }

        @Test func `a case of three values reads and prints its parts as one tuple`() throws {
            let coder = Optic.Case.Coder(Self.box, .init(Self.box), absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.marker("x")
                `Optic Tests`.integer
                `Optic Tests`.marker("x")
                `Optic Tests`.integer
            }
            try Self.round(.box(1, 2, 3), "1x2x3", coder)
        }

        @Test func `a case of four values reads and prints its parts as one tuple`() throws {
            let coder = Optic.Case.Coder(Self.tile, .init(Self.tile), absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.letters
                `Optic Tests`.integer
                `Optic Tests`.letters
            }
            try Self.round(.tile(1, "a", 2, "b"), "1a2b", coder)
        }
        @Test func `a case of a prism and its fold reads and prints its parts as one tuple`() throws {
            let coder = Optic.Case.Coder(Optic.Case(Self.range), absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.marker("-")
                `Optic Tests`.integer
            }
            try Self.round(.range(4, 7), "4-7", coder)
        }
        @Test func `a case of two values takes its prism alone`() throws {
            let coder = Optic.Case.Coder(Self.range, absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.marker("-")
                `Optic Tests`.integer
            }
            try Self.round(.range(3, 5), "3-5", coder)
            var output: Substring = ""
            #expect(throws: Failure.absent) { try coder.serialize(.box(1, 2, 3), into: &output) }
        }

        @Test func `a case of three or four values takes its optic case, and three their prism alone`() throws {
            let box = Optic.Case.Coder(Optic.Case(Self.box), absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.marker("x")
                `Optic Tests`.integer
                `Optic Tests`.marker("x")
                `Optic Tests`.integer
            }
            try Self.round(.box(4, 5, 6), "4x5x6", box)
            let prism = Optic.Case.Coder(Self.box, absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.marker("x")
                `Optic Tests`.integer
                `Optic Tests`.marker("x")
                `Optic Tests`.integer
            }
            try Self.round(.box(7, 8, 9), "7x8x9", prism)
            let tile = Optic.Case.Coder(Optic.Case(Self.tile), absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.letters
                `Optic Tests`.integer
                `Optic Tests`.letters
            }
            try Self.round(.tile(3, "e", 4, "f"), "3e4f", tile)
        }

        @Test func `a case of four values takes its prism alone`() throws {
            let coder = Optic.Case.Coder(Self.tile, absent: Failure.absent) {
                `Optic Tests`.integer
                `Optic Tests`.letters
                `Optic Tests`.integer
                `Optic Tests`.letters
            }
            try Self.round(.tile(8, "c", 9, "d"), "8c9d", coder)
        }
    }
#endif
