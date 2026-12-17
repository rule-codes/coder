#if Checkpoint
    import Coder
    import Testing

    @Suite(.timeLimit(.minutes(1))) struct `Coder.Choice.Two Tests` {
        enum Failure: Swift.Error, Equatable { case absent }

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
