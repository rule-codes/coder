#if (os(macOS) || os(Linux)) && !DEBUG
    import Always
    import Benchmark
    import Byte
    import Cardinal
    import Coder
    import Iterator
    import Map
    import Optic
    import Predicate
    import Repetition
    import Testing

    extension Allocations {
        typealias Bytes = Coder.Witness<Slice, Int, Slice, Refusal>

        typealias Separator = Coder.Witness<Slice, Void, Slice, Refusal>

        typealias Wire = Coder.Witness<ArraySlice<Byte>, Int, [Byte], CancellationError>

        typealias Elements = Iterator.Standard<IndexingIterator<[UInt8]>>

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let bytes = Bytes(
            parse: { (input: inout Slice) throws(Refusal) -> Int in
                guard let byte = input.popFirst() else { throw .absent }
                return Int(byte)
            },
            serialize: { _, _ in }
        )

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let separator = Separator(parse: { _ in () }, serialize: { _, _ in })

        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) static let wire = Wire(parse: { _ in 1 }, serialize: { _, _ in })

        static let elements: [UInt8] = [1, 2, 3]

        @Test
        func `Coding.parse(_:or:) makes no allocation`() {
            let input: Slice = [1]
            Self.record("Coding.parse(_:or:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try Self.bytes.parse(input, or: .absent))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Repetition.Coder makes at most one allocation`() {
            let repetition = Repetition((1 as Cardinal)...(3 as Cardinal), operation: Self.bytes)
            let coder = repetition.coder(separatedBy: Self.separator, rejected: { _ in true }, failure: { _ in .absent })
            let output = [1, 2]
            var input: Slice = [1, 2]
            var buffer: Slice = []
            Self.record("Repetition.Coder.init(_:separator:rejected:failure:)", expected: 0) {
                Benchmark.consume(
                    Repetition<ClosedRange<Cardinal>, Bytes>.Coder<Separator>(
                        repetition,
                        separator: Self.separator,
                        rejected: { _ in true },
                        failure: { _ in .absent }
                    )
                )
            }
            Self.record("Repetition.coder(rejected:failure:)", expected: 0) {
                Benchmark.consume(repetition.coder(rejected: { _ in true }, failure: { _ in .absent }))
            }
            Self.record("Repetition.coder(separatedBy:rejected:failure:)", expected: 0) {
                Benchmark.consume(
                    repetition.coder(separatedBy: Self.separator, rejected: { _ in true }, failure: { _ in .absent })
                )
            }
            Self.record("Repetition.Coder.parse(_:)", expected: 1) {
                input = [1]
                do throws(Refusal) {
                    Benchmark.consume(try coder.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Repetition.Coder.serialize(_:into:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try coder.serialize(output, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Predicate.Coder makes no allocation`() {
            let coder = Predicate<Int>.Coder(.always, Self.integer, failure: CancellationError())
            var input = 1
            var buffer = 0
            Self.record("Predicate.Coder.init(_:_:failure:)", expected: 0) {
                Benchmark.consume(Predicate<Int>.Coder(.always, Self.integer, failure: CancellationError()))
            }
            Self.record("Predicate.Coder.parse(_:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Predicate.Coder.serialize(_:into:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Coder.First makes no allocation`() {
            var input = Elements(Self.elements.makeIterator())
            var buffer: [UInt8] = []
            buffer.reserveCapacity(64)
            let element = Coder.First.Element<Elements, [UInt8]>()
            let literal = Coder.First.Literal<Elements, [UInt8]>([1])
            let matching = Coder.First.Where<Elements, [UInt8]>(expected: "one") { $0 == 1 }
            Self.record("Coder.First.Element.init()", expected: 0) {
                Benchmark.consume(Coder.First.Element<Elements, [UInt8]>())
            }
            Self.record("Coder.First.Element.parse(_:)", expected: 0) {
                input = Elements(Self.elements.makeIterator())
                do throws(Coder.First.Element<Elements, [UInt8]>.Failure) {
                    Benchmark.consume(try element.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Coder.First.Element.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Benchmark.consume(element.serialize(1, into: &buffer))
            }
            Self.record("Coder.First.Literal.init(_:)", expected: 0) {
                Benchmark.consume(Coder.First.Literal<Elements, [UInt8]>(Self.elements))
            }
            Self.record("Coder.First.Literal.parse(_:)", expected: 0) {
                input = Elements(Self.elements.makeIterator())
                do throws(Coder.First.Literal<Elements, [UInt8]>.Failure) {
                    Benchmark.consume(try literal.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Coder.First.Literal.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                Benchmark.consume(literal.serialize((), into: &buffer))
            }
            Self.record("Coder.First.Where.init(expected:_:)", expected: 0) {
                Benchmark.consume(Coder.First.Where<Elements, [UInt8]>(expected: "one") { $0 == 1 })
            }
            Self.record("Coder.First.Where.parse(_:)", expected: 0) {
                input = Elements(Self.elements.makeIterator())
                do throws(Coder.First.Where<Elements, [UInt8]>.Failure) {
                    Benchmark.consume(try matching.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Coder.First.Where.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                do throws(Coder.First.Where<Elements, [UInt8]>.Failure) {
                    Benchmark.consume(try matching.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Swift.Optional.Coder makes no allocation`() {
            let coder = Swift.Optional<Infallible>.Coder(Self.infallible)
            let prefixed = Swift.Optional<Wire>.Coder.Prefixed(Self.wire)
            var input = 1
            var buffer = 0
            var bytes: ArraySlice<Byte> = [Byte(bitPattern: 1), Byte(bitPattern: 1)]
            var wire: [Byte] = []
            wire.reserveCapacity(64)
            Self.record("Swift::Optional.Coder.parse(_:)", expected: 0) {
                do throws(Swift.Optional<Infallible>.Coder.Failure) {
                    Benchmark.consume(try coder.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Swift::Optional.Coder.serialize(_:into:)", expected: 0) {
                do throws(Swift.Optional<Infallible>.Coder.Failure) {
                    Benchmark.consume(try coder.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Swift::Optional.Coder.Prefixed.init(_:)", expected: 0) {
                Benchmark.consume(Swift.Optional<Wire>.Coder.Prefixed(Self.wire))
            }
            Self.record("Swift::Optional.Coder.Prefixed.parse(_:)", expected: 0) {
                bytes = [Byte(bitPattern: 1), Byte(bitPattern: 1)][...]
                do throws(Swift.Optional<Wire>.Coder.Prefixed.Failure) {
                    Benchmark.consume(try prefixed.parse(&bytes))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Swift::Optional.Coder.Prefixed.serialize(_:into:)", expected: 0) {
                wire.removeAll(keepingCapacity: true)
                do throws(Swift.Optional<Wire>.Coder.Prefixed.Failure) {
                    Benchmark.consume(try prefixed.serialize(1, into: &wire))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Swift.Array.Coder makes at most one allocation`() {
            let coder = Swift.Array<Wire>.Coder(Self.wire)
            let output = [1, 2]
            let encoded: ArraySlice<Byte> = [Byte(bitPattern: 2), Byte(bitPattern: 0)]
            var bytes = encoded
            var wire: [Byte] = []
            wire.reserveCapacity(64)
            Self.record("Swift::Array.Coder.init(_:least:)", expected: 0) {
                Benchmark.consume(Swift.Array<Wire>.Coder(Self.wire, least: .one))
            }
            Self.record("Swift::Array.Coder.parse(_:)", expected: 1) {
                bytes = encoded
                do throws(Swift.Array<Wire>.Coder.Failure) {
                    Benchmark.consume(try coder.parse(&bytes))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Swift::Array.Coder.serialize(_:into:)", expected: 0) {
                wire.removeAll(keepingCapacity: true)
                do throws(Swift.Array<Wire>.Coder.Failure) {
                    Benchmark.consume(try coder.serialize(output, into: &wire))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Always.Coder makes no allocation`() {
            let coder = Always<Void>.Coder<Int, Int>()
            var input = 1
            var buffer = 0
            Self.record("Always.coder(for:into:)", expected: 0) {
                Benchmark.consume(Always<Void>(()).coder(for: Int.self, into: Int.self))
            }
            Self.record("Always.Coder.parse(_:)", expected: 0) {
                Benchmark.consume(coder.parse(&input))
            }
            Self.record("Always.Coder.serialize(_:into:)", expected: 0) {
                Benchmark.consume(coder.serialize((), into: &buffer))
            }
        }

        @Test
        func `Map.Coder makes no allocation`() {
            let coder = Map<Int, Int, CancellationError>.Coder<Integer>(
                upstream: Self.integer,
                forward: { $0 },
                backward: { $0 }
            )
            let failure = Self.integer.failure(map: { _ in Refusal.absent })
            var input = 1
            var buffer = 0
            Self.record("Map.Coder.init(upstream:forward:backward:)", expected: 0) {
                Benchmark.consume(
                    Map<Int, Int, CancellationError>.Coder<Integer>(
                        upstream: Self.integer,
                        forward: { $0 },
                        backward: { $0 }
                    )
                )
            }
            Self.record("Map.Coder.parse(_:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Map.Coder.serialize(_:into:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try coder.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Map.Error.Coder.parse(_:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try failure.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Map.Error.Coder.serialize(_:into:)", expected: 0) {
                do throws(Refusal) {
                    Benchmark.consume(try failure.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Optic coders make no allocation`() {
            let isomorphism = Optic<Int, Int, Int, Int>.Isomorphism(forward: { $0 }, backward: { $0 })
            let partial = Optic<Int, Int, Int, Int>.Isomorphism.Partial<CancellationError, CancellationError>(
                forward: { $0 },
                backward: { $0 }
            )
            let adapter = partial.adapter
            let mapped = Self.integer.map(isomorphism)
            let adapted = Self.integer.map(adapter, forwardFailure: { $0 }, backwardFailure: { $0 })
            var input = 1
            var buffer = 0
            Self.record(
                "Coding.map(_: Optic<Output, Output, Focus, Focus>.Isomorphism.Partial<ForwardFailure, BackwardFailure>, forwardFailure: (ForwardFailure) -> Failure, backwardFailure: (BackwardFailure) -> Failure)",
                expected: 0
            ) {
                Benchmark.consume(Self.integer.map(partial, forwardFailure: { $0 }, backwardFailure: { $0 }))
            }
            Self.record("Optic.Isomorphism.Coder.init(_:_:)", expected: 0) {
                Benchmark.consume(Optic<Int, Int, Int, Int>.Isomorphism.Coder<Integer>(Self.integer, isomorphism))
            }
            Self.record("Optic.Isomorphism.Coder.parse(_:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try mapped.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Optic.Isomorphism.Coder.serialize(_:into:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try mapped.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Optic.Adapter.Coder.init(_:_:forwardFailure:backwardFailure:)", expected: 0) {
                Benchmark.consume(
                    Optic<Int, Int, Int, Int>.Adapter<CancellationError, CancellationError>.Coder<Integer>(
                        Self.integer,
                        adapter,
                        forwardFailure: { $0 },
                        backwardFailure: { $0 }
                    )
                )
            }
            Self.record("Optic.Adapter.Coder.parse(_:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try adapted.parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("Optic.Adapter.Coder.serialize(_:into:)", expected: 0) {
                do throws(CancellationError) {
                    Benchmark.consume(try adapted.serialize(1, into: &buffer))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif
