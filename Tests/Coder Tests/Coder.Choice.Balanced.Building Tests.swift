#if Checkpoint
    import Coder
    import Testing

    @Suite struct `Coder.Choice.Balanced.Building Tests` {
        private typealias Failure = `Coder.Choice.Two Tests`.Failure
        private typealias Number = Coder.Witness<Substring, Int, Substring, Failure>
        private typealias Block = Coder.Choice.Builder<Substring, Int, Substring, Failure>
        private typealias Balanced = Coder.Choice.Balanced

        private static func requireOrder<Count: Coder.Choice.Balanced.`Protocol`>(_ balanced: Count, count: Int) throws
        where
            Count.Folded.Input == Substring,
            Count.Folded.Output == Int,
            Count.Folded.Buffer == Substring,
            Count.Folded.Failure == Failure
        {
            let choice = balanced.folded(absent: .absent)
            for number in 0..<count {
                var input = Substring("\(number).")
                #expect(try choice.parse(&input) == number)
                #expect(input.isEmpty)
            }
            var any: Substring = "*"
            #expect(try choice.parse(&any) == 0)
        }

        private func leaf(_ number: Int) -> Coder.Choice.Balanced.Leaf<Number> {
            Balanced.Leaf(
                Number(
                    parse: { input throws(Failure) in
                        guard input == "*" || input == "\(number)." else { throw .absent }
                        input = ""
                        return number
                    },
                    serialize: { _, _ throws(Failure) in throw .absent }
                )
            )
        }

        @Test func `an alternative added to any count keeps every alternative, the earliest first`() throws {
            let top = Balanced.Top(leaf(0))
            let vacant = Balanced.Vacant(top)
            let full1 = Balanced.Full(leaf(1), top)
            let open1 = Balanced.Full(leaf(1), vacant)
            let full2 = Balanced.Full(leaf(2), full1)
            let open2 = Balanced.Full(leaf(2), open1)
            let full3 = Balanced.Full(leaf(3), full2)
            let open3 = Balanced.Full(leaf(3), open2)
            let full4 = Balanced.Full(leaf(4), full3)
            let open4 = Balanced.Full(leaf(4), open3)
            let full5 = Balanced.Full(leaf(5), full4)
            let open5 = Balanced.Full(leaf(5), open4)
            let full6 = Balanced.Full(leaf(6), full5)
            let open6 = Balanced.Full(leaf(6), open5)
            let full7 = Balanced.Full(leaf(7), full6)
            let open7 = Balanced.Full(leaf(7), open6)
            let full8 = Balanced.Full(leaf(8), full7)
            let open8 = Balanced.Full(leaf(8), open7)
            let full9 = Balanced.Full(leaf(9), full8)
            let open9 = Balanced.Full(leaf(9), open8)
            let full10 = Balanced.Full(leaf(10), full9)
            let open10 = Balanced.Full(leaf(10), open9)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full1, next: leaf(2)), count: 3)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open1, next: leaf(2)), count: 3)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full2, next: leaf(3)), count: 4)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open2, next: leaf(3)), count: 4)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full3, next: leaf(4)), count: 5)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open3, next: leaf(4)), count: 5)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full4, next: leaf(5)), count: 6)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open4, next: leaf(5)), count: 6)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full5, next: leaf(6)), count: 7)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open5, next: leaf(6)), count: 7)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full6, next: leaf(7)), count: 8)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open6, next: leaf(7)), count: 8)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full7, next: leaf(8)), count: 9)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open7, next: leaf(8)), count: 9)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full8, next: leaf(9)), count: 10)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open8, next: leaf(9)), count: 10)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full9, next: leaf(10)), count: 11)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open9, next: leaf(10)), count: 11)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: full10, next: leaf(11)), count: 12)
            try Self.requireOrder(Block.buildPartialBlock(accumulated: open10, next: leaf(11)), count: 12)
        }
    }
#endif
