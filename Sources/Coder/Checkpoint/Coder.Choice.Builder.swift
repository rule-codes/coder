#if Checkpoint
    public import Checkpoint
    public import Parser
    import Serializer

    extension Coder.Choice {

        @resultBuilder
        public struct Builder<
            Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Output: ~Copyable & Escapable,
            Buffer: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Failure: Swift::Error & Equatable
        > {}
    }

    extension Coder.Choice.Builder
    where
        Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
        Output: ~Copyable & Escapable,
        Buffer: Checkpoint.`Protocol` & ~Copyable & ~Escapable
    {

        @inlinable
        public static func buildExpression<C: Coding>(
            _ coder: C
        ) -> C
        where
            C.Input == Input,
            C.Output == Output,
            C.Buffer == Buffer,
            C.Failure == Failure,
            C.Input: ~Copyable & ~Escapable,
            C.Output: ~Copyable & Escapable,
            C.Buffer: ~Copyable & ~Escapable
        {
            coder
        }

        @inlinable
        public static func buildPartialBlock<C: Coding>(
            first: C
        ) -> Coder.Choice.Deferred<C>
        where
            C.Input == Input,
            C.Output == Output,
            C.Buffer == Buffer,
            C.Failure == Failure,
            C.Input: ~Copyable & ~Escapable,
            C.Output: ~Copyable & Escapable,
            C.Buffer: ~Copyable & ~Escapable
        {
            .init { _ in first }
        }

        @inlinable
        public static func buildPartialBlock<Accumulated: Coding, Next: Coding>(
            accumulated: Coder.Choice.Deferred<Accumulated>,
            next: Next
        ) -> Coder.Choice.Deferred<Coder.Choice.Two<Accumulated, Next>>
        where
            Accumulated.Input == Input,
            Accumulated.Output == Output,
            Accumulated.Buffer == Buffer,
            Accumulated.Failure == Failure,
            Next.Input == Input,
            Next.Output == Output,
            Next.Buffer == Buffer,
            Next.Failure == Failure,
            Accumulated.Input: ~Copyable & ~Escapable,
            Accumulated.Output: ~Copyable & Escapable,
            Accumulated.Buffer: ~Copyable & ~Escapable,
            Next.Input: ~Copyable & ~Escapable,
            Next.Output: ~Copyable & Escapable,
            Next.Buffer: ~Copyable & ~Escapable
        {
            .init { absent in Coder.Choice.Two(accumulated(absent: absent), next, absent: absent) }
        }
    }

#endif
