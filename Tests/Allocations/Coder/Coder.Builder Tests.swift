#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Coder
    import Either
    import Pair
    import Testing

    extension Allocations {
        typealias Integer = Coder.Witness<Int, Int, Int, CancellationError>

        typealias Refused = Coder.Witness<Int, Int, Int, Refusal>

        typealias Infallible = Coder.Witness<Int, Int, Int, Never>

        typealias Unit = Coder.Witness<Int, Void, Int, CancellationError>

        typealias InfallibleUnit = Coder.Witness<Int, Void, Int, Never>

        typealias Built = Coder.Builder<Int, Int>

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let integer = Integer(parse: { _ in 1 }, serialize: { _, _ in })

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let refused = Refused(parse: { _ in 1 }, serialize: { _, _ in })

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let infallible = Infallible(parse: { _ in 1 }, serialize: { _, _ in })

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let unit = Unit(parse: { _ in () }, serialize: { _, _ in })

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let infallibleUnit = InfallibleUnit(parse: { _ in () }, serialize: { _, _ in })

        static let partialBlock = "Coder.Builder.buildPartialBlock(accumulated: A, next: N)"

        @Test
        func `Coder.Builder.buildPartialBlock(accumulated:next:) pairs make no allocation`() {
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.integer, next: Self.integer))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.integer, next: Self.refused))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.infallible, next: Self.integer))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.integer, next: Self.infallible))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.infallible, next: Self.infallible))
            }
        }

        @Test
        func `Coder.Builder.buildPartialBlock(accumulated:next:) skips make no allocation`() {
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.integer, next: Self.unit))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.unit, next: Self.integer))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.unit, next: Self.unit))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.infallible, next: Self.infallibleUnit))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.infallibleUnit, next: Self.infallible))
            }
            Self.record(Self.partialBlock, expected: 0) {
                Benchmark.consume(Built.buildPartialBlock(accumulated: Self.infallibleUnit, next: Self.infallibleUnit))
            }
        }

        @Test
        func `Coder.Builder.buildEither and buildExpression make no allocation`() {
            let either = Either<Integer, Refused>.left(Self.integer)
            Self.record("Coder.Builder.buildEither(first:)", expected: 0) {
                Benchmark.consume(Built.buildEither(first: Self.integer) as Either<Integer, Refused>.Coder)
            }
            Self.record("Coder.Builder.buildEither(second:)", expected: 0) {
                Benchmark.consume(Built.buildEither(second: Self.refused) as Either<Integer, Refused>.Coder)
            }
            Self.record("Coder.Builder.buildExpression(_: Either<L, R>)", expected: 0) {
                Benchmark.consume(Built.buildExpression(either))
            }
        }

        @Test
        func `Either.Coder makes no allocation`() {
            let either = Either<Integer, Refused>.left(Self.integer)
            let coder = Either<Integer, Refused>.Coder(either)
            var input = 1
            var buffer = 0
            Self.record("Either.Coder.init(_:)", expected: 0) {
                Benchmark.consume(Either<Integer, Refused>.Coder(either))
            }
            Self.record("Either.coder()", expected: 0) {
                Benchmark.consume(either.coder())
            }
            Self.record("Either.Coder.parse(_:)", expected: 0) {
                do throws(Either<CancellationError, Refusal>) {
                    Benchmark.consume(try coder.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Either.Coder.serialize(_:into:)", expected: 0) {
                do throws(Either<CancellationError, Refusal>) {
                    Benchmark.consume(try coder.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Pair.Coder makes no allocation`() {
            let coder = Pair<Integer, Integer>.Coder<CancellationError>(
                Self.integer,
                Self.integer,
                failure: { either in
                    switch either {
                    case .left(let failure), .right(let failure): failure
                    }
                }
            )
            let output = Pair(1, 2)
            var input = 1
            var buffer = 0
            Self.record("Pair::Pair.Coder.init(_:_:failure:)", expected: 0) {
                Benchmark.consume(
                    Pair<Integer, Integer>.Coder<CancellationError>(
                        Self.integer,
                        Self.integer,
                        failure: { either in
                            switch either {
                            case .left(let failure), .right(let failure): failure
                            }
                        }
                    )
                )
            }
            Self.record("Pair::Pair.Coder.parse(_:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Pair::Pair.Coder.serialize(_:into:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.serialize(output, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Pair.coder() makes no allocation`() {
            Self.record("Pair::Pair.coder()", expected: 0) {
                Benchmark.consume(Pair(Self.integer, Self.refused).coder())
            }
            Self.record("Pair::Pair.coder()", expected: 0) {
                Benchmark.consume(Pair(Self.integer, Self.integer).coder())
            }
            Self.record("Pair::Pair.coder()", expected: 0) {
                Benchmark.consume(Pair(Self.infallible, Self.integer).coder())
            }
            Self.record("Pair::Pair.coder()", expected: 0) {
                Benchmark.consume(Pair(Self.integer, Self.infallible).coder())
            }
            Self.record("Pair::Pair.coder()", expected: 0) {
                Benchmark.consume(Pair(Self.infallible, Self.infallible).coder())
            }
        }

        @Test
        func `Skip.Coder makes no allocation`() {
            let coder = Skip<Int, Void>.Coder<Integer, Unit, CancellationError>(
                Self.integer,
                Self.unit,
                failure: { either in
                    switch either {
                    case .left(let failure), .right(let failure): failure
                    }
                }
            )
            var input = 1
            var buffer = 0
            Self.record("Skip.Coder.init(_:_:leading:failure:)", expected: 0) {
                Benchmark.consume(
                    Skip<Int, Void>.Coder<Integer, Unit, CancellationError>(
                        Self.integer,
                        Self.unit,
                        failure: { either in
                            switch either {
                            case .left(let failure), .right(let failure): failure
                            }
                        }
                    )
                )
            }
            Self.record("Skip.Coder.parse(_:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Skip.Coder.serialize(_:into:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif
