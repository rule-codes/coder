#if Optic
    public import Optic

    extension Optic.Isomorphism where Source: ~Copyable, Target == Source, Replacement == Focus {
        public struct Coder<Upstream: Coding & ~Copyable>: Coding, ~Copyable
        where
            Upstream.Output == Source,
            Upstream.Input: ~Copyable & ~Escapable,
            Upstream.Buffer: ~Copyable & ~Escapable
        {
            public let upstream: Upstream

            public let isomorphism: Optic<Source, Source, Focus, Focus>.Isomorphism

            @inlinable public init(
                _ upstream: consuming Upstream,
                _ isomorphism: Optic<Source, Source, Focus, Focus>.Isomorphism
            ) {
                self.upstream = upstream
                self.isomorphism = isomorphism
            }
        }
    }

    extension Optic.Isomorphism.Coder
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
            isomorphism.forward(try upstream.parse(&input))
        }

        @inlinable public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        )
            throws(Failure)
        {
            try upstream.serialize(isomorphism.backward(copy output), into: &buffer)
        }
    }

    extension Optic.Isomorphism.Coder: Copyable
    where
        Source: ~Copyable,
        Upstream: Coding & Copyable,
        Upstream.Input: ~Copyable & ~Escapable,
        Upstream.Buffer: ~Copyable & ~Escapable
    {}
#endif
