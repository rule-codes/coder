#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Coder
    import Testing

    extension Allocations {
        static let identity = ObjectIdentifier(Allocations.self)

        @Test
        func `Coder.Trail.enter(_:named:) opens a record`() {
            // CEILING: The list of open records is made with its first record.
            Self.record("Coder.Trail.enter(_:named:)", expected: 1) {
                var trail = Coder.Trail()
                Benchmark.consume(trail.enter(Self.identity, named: "Node"))
            }
        }

        @Test
        func `Coder.Trail.leave(named:) closes a record that does not hold itself`() {
            // CEILING: The list of open records that entering makes is the one allocation; leaving makes none.
            Self.record("Coder.Trail.leave(named:)", expected: 1) {
                var trail = Coder.Trail()
                _ = trail.enter(Self.identity, named: "Node")
                Benchmark.consume(trail.leave(named: "Node"))
            }
        }

        @Test
        func `Coder.Trail.name(_:for:) keeps the name of an identity`() {
            // CEILING: One table of names by identity and one set of the names taken, each made with its first entry.
            Self.record("Coder.Trail.name(_:for:)", expected: 2) {
                var trail = Coder.Trail()
                Benchmark.consume(trail.name("Node", for: Self.identity))
            }
        }
    }
#endif
