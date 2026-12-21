#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Carrier
    import Coder
    import Either
    import Operation
    import Optic
    import Testing

    extension Allocations {
        enum Doubled: Operation.Symbol {
            typealias Input = Int

            typealias Output = Int

            typealias Failure = Never
        }

        typealias Doubling = Operation.Application<Doubled>

        typealias CallOptic = Optic<Call, Call, Doubling, Doubling>

        typealias PairOptic = Optic<Int, Int, (Int, Int), (Int, Int)>

        enum Call: Operation.Coproduct {
            case doubled(Doubling)

            typealias Owner = Void

            static func run(_ owner: Void, _ call: consuming Self) async {}

            struct Cases {
                var doubled: CallOptic.Case {
                    .init(
                        prism: CallOptic.Prism(
                            match: { call in
                                switch call {
                                case .doubled(let application): .right(application)
                                }
                            },
                            embed: { application in Call.doubled(application) }
                        ),
                        fold: CallOptic.Fold { call, body in
                            switch call {
                            case .doubled(let application): body(application)
                            }
                            return true
                        }
                    )
                }
            }

            static var cases: Cases {
                Cases()
            }
        }

        struct Meters: Carrier.`Protocol` {
            var underlying: Int

            init(_ underlying: Int) {
                self.underlying = underlying
            }
        }

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let callCase = Call.cases.doubled

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let pairPrism = PairOptic.Prism(match: { _ in .right((1, 2)) }, embed: { _ in 0 })

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let pairFold = PairOptic.Fold { _, body in
            body((1, 2))
            return true
        }

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let numberPrism = Optic<Int, Int, Int, Int>.Prism(match: { .right($0) }, embed: { $0 })

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let numberFold = Optic<Int, Int, Int, Int>.Fold { number, body in
            body(number)
            return true
        }

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let pairCase = PairOptic.Case(prism: Self.pairPrism, fold: Self.pairFold)

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let application = Doubling.Coder(Self.integer)

        @Test
        func `Operation._Application.Coder makes no allocation`() {
            var input = 1
            var buffer = 0
            let output = Doubling(1)
            Self.record("Operation._Application.Coder.init(_:)", expected: 0) {
                Benchmark.consume(Doubling.Coder(Self.integer))
            }
            Self.record("Operation._Application.Coder.parse(_:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try Self.application.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Operation._Application.Coder.serialize(_:into:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try Self.application.serialize(output, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Optic.Case.Coder over an operation makes no allocation`() {
            let prism = Self.callCase.prism
            let fold = Self.callCase.fold
            let failure = CancellationError()
            typealias Case = CallOptic.Case.Coder<Int, Doubling.Coder<Integer>>
            Self.record(
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Prism, _: Optic::Optic<Source, Source, Focus, Focus>.Fold, absent: Content.Failure, content: Inner)",
                expected: 0
            ) {
                Benchmark.consume(Case(prism, fold, absent: failure, content: Self.integer))
            }
            Self.record(
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Prism, _: Optic::Optic<Source, Source, Focus, Focus>.Fold, absent: Content.Failure, content: () -> Inner)",
                expected: 0
            ) {
                Benchmark.consume(Case(prism, fold, absent: failure) { Self.integer })
            }
            Self.record(
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Case, absent: Content.Failure, content: Inner)",
                expected: 0
            ) {
                Benchmark.consume(Case(Self.callCase, absent: failure, content: Self.integer))
            }
            Self.record(
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Case, absent: Content.Failure, content: () -> Inner)",
                expected: 0
            ) {
                Benchmark.consume(Case(Self.callCase, absent: failure) { Self.integer })
            }
            Self.record(
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Case, absent: Content.Failure, content: () -> Content)",
                expected: 0
            ) {
                Benchmark.consume(Case(Self.callCase, absent: failure) { Self.application })
            }
            Self.record(
                "Optic.Case.Coder.init(_: KeyPath<Source.Cases, Optic::Optic<Source, Source, Focus, Focus>.Case>, absent: Content.Failure, content: Content)",
                expected: 0
            ) {
                Benchmark.consume(Case(\.doubled, absent: failure, content: Self.application))
            }
            Self.record(
                "Optic.Case.Coder.init(_: KeyPath<Source.Cases, Optic::Optic<Source, Source, Focus, Focus>.Case>, absent: Content.Failure, content: () -> Content)",
                expected: 0
            ) {
                Benchmark.consume(Case(\.doubled, absent: failure) { Self.application })
            }
            Self.record(
                "Optic.Case.Coder.init(_: KeyPath<Source.Cases, Optic::Optic<Source, Source, Focus, Focus>.Case>, absent: Content.Failure, content: Inner)",
                expected: 0
            ) {
                Benchmark.consume(Case(\.doubled, absent: failure, content: Self.integer))
            }
            Self.record(
                "Optic.Case.Coder.init(_: KeyPath<Source.Cases, Optic::Optic<Source, Source, Focus, Focus>.Case>, absent: Content.Failure, content: () -> Inner)",
                expected: 0
            ) {
                Benchmark.consume(Case(\.doubled, absent: failure) { Self.integer })
            }
        }

        @Test
        func `Optic.Case.Coder parse and serialize make no allocation`() {
            let coder = CallOptic.Case.Coder<Int, Doubling.Coder<Integer>>(
                Self.callCase,
                absent: CancellationError(),
                content: Self.application
            )
            let output = Call.doubled(Doubling(1))
            var input = 1
            var buffer = 0
            Self.record("Optic.Case.Coder.parse(_:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Optic.Case.Coder.serialize(_:into:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.serialize(output, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Optic.Case.Coder over parts makes no allocation`() {
            let failure = CancellationError()
            let prismFold =
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Prism, _: Optic::Optic<Source, Source, Focus, Focus>.Fold, absent: Parts.Failure, content: () -> Parts)"
            let prism =
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Prism, absent: Parts.Failure, content: () -> Parts)"
            let optic =
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Case, absent: Parts.Failure, content: () -> Parts)"
            Self.record(prismFold, expected: 0) {
                Benchmark.consume(
                    PairOptic.Case.Coder(Self.pairPrism, Self.pairFold, absent: failure) {
                        Self.integer
                        Self.integer
                    }
                )
            }
            // CEILING: The fold made from the prism keeps the prism in the context of its visit.
            Self.record(prism, expected: 1) {
                Benchmark.consume(
                    PairOptic.Case.Coder(Self.pairPrism, absent: failure) {
                        Self.integer
                        Self.integer
                    }
                )
            }
            Self.record(optic, expected: 0) {
                Benchmark.consume(
                    PairOptic.Case.Coder(Self.pairCase, absent: failure) {
                        Self.integer
                        Self.integer
                    }
                )
            }
            // CEILING: The fold made from the prism keeps the prism in the context of its visit.
            Self.record(
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Prism, absent: Content.Failure, content: () -> Content)",
                expected: 1
            ) {
                Benchmark.consume(
                    Optic<Int, Int, Int, Int>.Case.Coder(Self.numberPrism, absent: failure) { Self.integer }
                )
            }
            Self.record(
                "Optic.Case.Coder.init(_: Optic::Optic<Source, Source, Focus, Focus>.Prism, _: Optic::Optic<Source, Source, Focus, Focus>.Fold, absent: Content.Failure, content: () -> Content)",
                expected: 0
            ) {
                Benchmark.consume(
                    Optic<Int, Int, Int, Int>.Case.Coder(Self.numberPrism, Self.numberFold, absent: failure) { Self.integer }
                )
            }
        }

        @Test
        func `Coding.map(representing:) makes no allocation`() {
            Self.record("Coding.map(representing:)", expected: 0) {
                Benchmark.consume(Self.integer.map(representing: Meters.self))
            }
        }
    }
#endif
