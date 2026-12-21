#if Optic
    public import Optic

    extension Optic.Adapter where Source: ~Copyable, Target == Source, Replacement == Focus {
        public struct Coder<Upstream: Coding & ~Copyable>: Coding, ~Copyable
        where
            Upstream.Output == Source,
            Upstream.Input: ~Copyable & ~Escapable,
            Upstream.Buffer: ~Copyable & ~Escapable
        {
            public let upstream: Upstream

            public let adapter: Optic<Source, Source, Focus, Focus>.Adapter<ForwardFailure, BackwardFailure>

            public let failure:
                (
                    forward: (ForwardFailure) -> Upstream.Failure,
                    backward: (BackwardFailure) -> Upstream.Failure
                )

            @inlinable public init(
                _ upstream: consuming Upstream,
                _ adapter: Optic<Source, Source, Focus, Focus>.Adapter<ForwardFailure, BackwardFailure>,
                forwardFailure: @escaping (ForwardFailure) -> Upstream.Failure,
                backwardFailure: @escaping (BackwardFailure) -> Upstream.Failure
            ) {
                self.upstream = upstream
                self.adapter = adapter
                self.failure = (forward: forwardFailure, backward: backwardFailure)
            }
        }
    }

    extension Optic.Adapter.Coder
    where
        Source: ~Copyable,
        Upstream: ~Copyable,
        Upstream.Input: ~Copyable & ~Escapable,
        Upstream.Buffer: ~Copyable & ~Escapable
    {
        public typealias Input = Upstream.Input

        public typealias Output = Focus

        public typealias Buffer = Upstream.Buffer

        public typealias Failure = Upstream.Failure

        @inlinable public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let value = try upstream.parse(&input)
            do throws(ForwardFailure) {
                return try adapter.forward(value)
            } catch {
                throw failure.forward(error)
            }
        }

        @inlinable public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        )
            throws(Failure)
        {
            let value: Source
            do throws(BackwardFailure) {
                value = try adapter.backward(copy output)
            } catch {
                throw failure.backward(error)
            }
            try upstream.serialize(value, into: &buffer)
        }
    }

    extension Optic.Adapter.Coder: Copyable
    where
        Source: ~Copyable,
        Upstream: Coding & Copyable,
        Upstream.Input: ~Copyable & ~Escapable,
        Upstream.Buffer: ~Copyable & ~Escapable
    {}
#endif
