#if Map
    public import Map

    extension Coding
    where
        Self: ~Copyable,
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable & Escapable,
        Buffer: ~Copyable & ~Escapable
    {
        @inlinable public consuming func map<New: ~Copyable>(
            to forward: @escaping (consuming Output) -> New,
            from backward: @escaping (borrowing New) -> Output
        ) -> Map<Output, New, Failure>.Coder<Self> {
            .init(
                upstream: self,
                forward: { value throws(Failure) in forward(value) },
                backward: { value throws(Failure) in backward(value) }
            )
        }

        @_disfavoredOverload
        @inlinable public consuming func map<New: ~Copyable>(
            to forward: @escaping (consuming Output) throws(Failure) -> New,
            from backward: @escaping (borrowing New) throws(Failure) -> Output
        ) -> Map<Output, New, Failure>.Coder<Self> {
            .init(upstream: self, forward: forward, backward: backward)
        }

        // swift-linter:disable:next compound identifier
        // REASON: rule I10 names it: the thrown type of a parser, serializer or coder is changed
        // by `mapFailure(_:)`. It is the Coding overload of `Parsing.mapFailure` and
        // `Serializing.mapFailure`, and must have their name to be chosen over both for a coder.
        @inlinable public consuming func mapFailure<E: Swift::Error>(
            _ transform: @escaping (Failure) -> E
        )
            -> Map<Failure, E, Never>.Error.Coder<Self>
        {
            .init(self, transform)
        }
    }
#endif
