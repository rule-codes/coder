#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Coder
    import Testing

    extension Allocations {
        @Test
        func `Coder.Witness.init(_:) keeps its composition`() {
            let composition = Coder.Witness<Int, Int, Int, CancellationError>(
                parse: { _ in 1 },
                serialize: { _, _ in }
            )
            Self.record("Coder.Witness.init(_:)", expected: 2) {
                Benchmark.consume(Coder.Witness<Int, Int, Int, CancellationError>({ composition }))
            }
        }

        @Test
        func `Coder.Witness.init(_:_:content:) keeps its composition`() {
            let composition = Coder.Witness<Int, Int, Int, CancellationError>(
                parse: { _ in 1 },
                serialize: { _, _ in }
            )
            Self.record("Coder.Witness.init(_:_:content:)", expected: 2) {
                Benchmark.consume(
                    Coder.Witness<Int, Int, Int, CancellationError>(Int.self, Int.self, content: { composition })
                )
            }
        }

        @Test
        func `Coder.Witness.init(_:from:content:) keeps its composition`() {
            let composition = Coder.Witness<Int, Int, Int, CancellationError>(
                parse: { _ in 1 },
                serialize: { _, _ in }
            )
            Self.record("Coder.Witness.init(_:from:content:)", expected: 2) {
                Benchmark.consume(
                    Coder.Witness<Int, Int, Int, CancellationError>(
                        { _ in 1 },
                        from: { _ in 1 },
                        content: { composition }
                    )
                )
            }
        }
    }
#endif
