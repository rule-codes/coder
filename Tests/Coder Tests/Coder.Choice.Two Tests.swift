#if Checkpoint
    import Coder
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite(.hang) struct `Coder.Choice.Two Tests` {
        enum Failure: Swift.Error, Equatable { case absent, fatal }

        static func refusing(_ failure: Failure) -> Coder.Witness<Substring, Int, Substring, Failure> {
            Coder.Witness(
                parse: { input throws(Failure) in
                    input = input.dropFirst()
                    throw failure
                },
                serialize: { _, buffer throws(Failure) in
                    buffer.append("!")
                    throw failure
                }
            )
        }

        static func number(_ value: Int) -> Coder.Witness<Substring, Int, Substring, Failure> {
            Coder.Witness(
                parse: { input throws(Failure) in
                    guard input.hasPrefix("\(value).") else { throw .absent }
                    input.removeFirst("\(value).".count)
                    return value
                },
                serialize: { output, buffer throws(Failure) in
                    guard output == value else { throw .absent }
                    buffer.append(contentsOf: "\(output).")
                }
            )
        }

        static func tagged(_ tag: Int, _ prefix: Character) -> Coder.Witness<Substring, Int, Substring, Failure> {
            Coder.Witness(
                parse: { input throws(Failure) in
                    guard input.first == prefix else { throw .absent }
                    input.removeFirst()
                    return tag
                },
                serialize: { output, buffer throws(Failure) in
                    guard output == tag else { throw .absent }
                    buffer.append(prefix)
                }
            )
        }

        @Test func `the earliest of seven matching alternatives wins`() throws {
            let choice = Coder.Choice.Sequence(absent: Failure.absent) {
                Self.tagged(0, "x")
                Self.tagged(1, "y")
                Self.tagged(2, "z")
                Self.tagged(3, "y")
                Self.tagged(4, "w")
                Self.tagged(5, "w")
                Self.tagged(6, "v")
            }
            for (text, tag) in [("y", 1), ("w", 4), ("v", 6), ("x", 0)] {
                var input = Substring(text)
                #expect(try choice.parse(&input) == tag)
                #expect(input.isEmpty)
            }
            var rest: Substring = "q"
            #expect(throws: Failure.absent) { try choice.parse(&rest) }
            #expect(rest == "q")
            var output: Substring = ""
            try choice.serialize(5, into: &output)
            #expect(output == "w")
        }

        @Test(arguments: [(Failure.absent, "ab", "x"), (Failure.fatal, "b", "x!")])
        func `a last alternative that is absent is undone, and one that fails for good is not`(
            failure: Failure,
            input rest: String,
            output written: String
        ) {
            let choice = Coder.Choice.Two(Self.refusing(.absent), Self.refusing(failure), absent: Failure.absent)
            var input: Substring = "ab"
            #expect(throws: failure) { try choice.parse(&input) }
            #expect(input == rest)
            var output: Substring = "x"
            #expect(throws: failure) { try choice.serialize(1, into: &output) }
            #expect(output == written)
        }

        @Test func `a chain of 32 alternatives is copyable at once`() throws {
            let numbers = [
                Coder.Choice.Sequence(absent: Failure.absent) {
                    Self.number(0)
                    Self.number(1)
                    Self.number(2)
                    Self.number(3)
                    Self.number(4)
                    Self.number(5)
                    Self.number(6)
                    Self.number(7)
                    Self.number(8)
                    Self.number(9)
                    Self.number(10)
                    Self.number(11)
                    Self.number(12)
                    Self.number(13)
                    Self.number(14)
                    Self.number(15)
                    Self.number(16)
                    Self.number(17)
                    Self.number(18)
                    Self.number(19)
                    Self.number(20)
                    Self.number(21)
                    Self.number(22)
                    Self.number(23)
                    Self.number(24)
                    Self.number(25)
                    Self.number(26)
                    Self.number(27)
                    Self.number(28)
                    Self.number(29)
                    Self.number(30)
                    Self.number(31)
                }
            ]
            var input: Substring = "31.tail"
            #expect(try numbers[0].parse(&input) == 31)
            #expect(input == "tail")
            var output: Substring = ""
            try numbers[0].serialize(17, into: &output)
            #expect(output == "17.")
        }
    }
#endif
