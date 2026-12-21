#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Checkpoint
    import Coder
    import Testing

    extension Allocations {
        enum Refusal: Swift.Error, Equatable {
            case absent
        }

        typealias Slice = ArraySlice<UInt8>

        typealias Alternative = Coder.Witness<Slice, Int, Slice, Refusal>

        typealias Building = Coder.Choice.Builder<Slice, Int, Slice, Refusal>

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let alternative = Alternative(parse: { _ in 1 }, serialize: { _, _ in })

        @Test
        func `Coder.Choice.Builder.buildExpression(_:) makes no allocation`() {
            Self.record("Coder.Choice.Builder.buildExpression(_:)", expected: 0) {
                Benchmark.consume(Building.buildExpression(Self.alternative))
            }
        }

        @Test
        func `Coder.Choice.Builder.buildPartialBlock(first:) makes no allocation`() {
            let leaf = Coder.Choice.Balanced.Leaf(Self.alternative)
            Self.record("Coder.Choice.Builder.buildPartialBlock(first:)", expected: 0) {
                Benchmark.consume(Building.buildPartialBlock(first: leaf))
            }
        }

        @Test
        func `Coder.Choice.Builder.buildPartialBlock(accumulated:next:) makes no allocation`() {
            let vacant = Coder.Choice.Balanced.Vacant(1)
            Self.record("Coder.Choice.Builder.buildPartialBlock(accumulated:next:)", expected: 0) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: vacant, next: 2))
            }
        }

        @Test
        func `Coder.Choice.Balanced folded(absent:) makes no allocation`() {
            let leaf = Coder.Choice.Balanced.Leaf(Self.alternative)
            let top = Coder.Choice.Balanced.Top(leaf)
            let vacant = Coder.Choice.Balanced.Vacant(top)
            let pair = Coder.Choice.Balanced.Pair(leaf, leaf)
            let full = Coder.Choice.Balanced.Full(leaf, top)
            Self.record("Coder.Choice.Balanced.Leaf.folded(absent:)", expected: 0) {
                Benchmark.consume(leaf.folded(absent: .absent))
            }
            Self.record("Coder.Choice.Balanced.Top.folded(absent:)", expected: 0) {
                Benchmark.consume(top.folded(absent: .absent))
            }
            Self.record("Coder.Choice.Balanced.Vacant.folded(absent:)", expected: 0) {
                Benchmark.consume(vacant.folded(absent: .absent))
            }
            Self.record("Coder.Choice.Balanced.Pair.folded(absent:)", expected: 0) {
                Benchmark.consume(pair.folded(absent: .absent))
            }
            Self.record("Coder.Choice.Balanced.Full.folded(absent:)", expected: 0) {
                Benchmark.consume(full.folded(absent: .absent))
            }
        }

        @Test
        func `Coder.Choice.Two makes no allocation`() {
            let two = Coder.Choice.Two(Self.alternative, Self.alternative, absent: Refusal.absent)
            var input: Slice = [1, 2]
            var buffer: Slice = []
            Self.record("Coder.Choice.Two.init(_:_:absent:)", expected: 0) {
                Benchmark.consume(Coder.Choice.Two(Self.alternative, Self.alternative, absent: Refusal.absent))
            }
            Self.record("Coder.Choice.Two.parse(_:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try two.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Coder.Choice.Two.serialize(_:into:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try two.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Coder.Choice.Sequence makes no allocation`() {
            let sequence = Coder.Choice.Sequence(absent: Refusal.absent) {
                Self.alternative
                Self.alternative
            }
            var input: Slice = [1, 2]
            var buffer: Slice = []
            Self.record("Coder.Choice.Sequence.init(absent:_:)", expected: 0) {
                Benchmark.consume(
                    Coder.Choice.Sequence(absent: Refusal.absent) {
                        Self.alternative
                        Self.alternative
                    }
                )
            }
            Self.record("Coder.Choice.Sequence.parse(_:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try sequence.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Coder.Choice.Sequence.serialize(_:into:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try sequence.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Coder.Choice.Optional makes no allocation`() {
            let optional = Coder.Choice.Optional(Self.alternative, rejected: { $0 == .absent })
            var input: Slice = [1, 2]
            var buffer: Slice = []
            Self.record("Coder.Choice.Optional.init(_:rejected:)", expected: 0) {
                Benchmark.consume(Coder.Choice.Optional(Self.alternative, rejected: { $0 == .absent }))
            }
            Self.record("Coding.optional(rejected:)", expected: 0) {
                Benchmark.consume(Self.alternative.optional(rejected: { $0 == .absent }))
            }
            Self.record("Coder.Choice.Optional.parse(_:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try optional.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Coder.Choice.Optional.serialize(_:into:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try optional.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 1 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Top(1)
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Top<T0>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 2 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1))
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Top<T1>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 3 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1))
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Vacant<Higher>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 4 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1)))
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Top<T2>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 5 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1)))
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Vacant<Higher>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 6 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1))))
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Top<T3>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 7 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1))))
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Vacant<Higher>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 8 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1)))))
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Top<T4>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 9 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1)))))
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Vacant<Higher>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 10 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1)))))
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Top<T5>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 11 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1)))))
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Vacant<Higher>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 12 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1))))))
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Top<T6>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 13 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1)))))
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Vacant<Higher>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 14 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(
                        1,
                        Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1)))))
                    )
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Top<T7>>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 15 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(
                        1,
                        Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1)))))
                    )
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Vacant<Higher>>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 16 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(
                        1,
                        Coder.Choice.Balanced.Full(
                            1,
                            Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1)))))
                        )
                    )
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Top<T8>>>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 17 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(
                        1,
                        Coder.Choice.Balanced.Full(
                            1,
                            Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1)))))
                        )
                    )
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Vacant<Higher>>>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 18 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(
                        1,
                        Coder.Choice.Balanced.Full(
                            1,
                            Coder.Choice.Balanced.Full(
                                1,
                                Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1)))))
                            )
                        )
                    )
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Full<T8, Coder.Choice.Balanced.Top<T9>>>>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 19 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(
                        1,
                        Coder.Choice.Balanced.Full(
                            1,
                            Coder.Choice.Balanced.Full(
                                1,
                                Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1)))))
                            )
                        )
                    )
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Full<T8, Coder.Choice.Balanced.Vacant<Higher>>>>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 20 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(
                        1,
                        Coder.Choice.Balanced.Full(
                            1,
                            Coder.Choice.Balanced.Full(
                                1,
                                Coder.Choice.Balanced.Full(
                                    1,
                                    Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Top(1)))))
                                )
                            )
                        )
                    )
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Full<T8, Coder.Choice.Balanced.Full<T9, Coder.Choice.Balanced.Top<T10>>>>>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
        @Test
        func `Coder.Choice.Balanced.Building.buildPartialBlock(accumulated:next:) overload 21 makes no allocation`() {
            let accumulated = Coder.Choice.Balanced.Full(
                1,
                Coder.Choice.Balanced.Full(
                    1,
                    Coder.Choice.Balanced.Full(
                        1,
                        Coder.Choice.Balanced.Full(
                            1,
                            Coder.Choice.Balanced.Full(
                                1,
                                Coder.Choice.Balanced.Full(
                                    1,
                                    Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Full(1, Coder.Choice.Balanced.Vacant(1)))))
                                )
                            )
                        )
                    )
                )
            )
            Self.record(
                "Coder.Choice.Balanced.Building.buildPartialBlock(accumulated: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Full<T8, Coder.Choice.Balanced.Full<T9, Coder.Choice.Balanced.Vacant<Higher>>>>>>>>>>>, next: Next)",
                expected: 0
            ) {
                Benchmark.consume(Building.buildPartialBlock(accumulated: accumulated, next: 1))
            }
        }
    }
#endif
