#if Checkpoint
    public import Checkpoint
    public import Parser
    import Serializer

    extension Parser.Choice.Coder {

        @resultBuilder
        public struct Builder<
            Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Output: ~Copyable & Escapable,
            Buffer: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Failure: Swift::Error & Equatable
        > {}
    }

    extension Parser.Choice.Coder.Builder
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
        ) -> Parser.Choice.Coder.Deferred<C>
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
            accumulated: Parser.Choice.Coder.Deferred<Accumulated>,
            next: Next
        ) -> Parser.Choice.Coder.Deferred<Parser.Choice.Coder.Two<Accumulated, Next>>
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
            .init { absent in Parser.Choice.Coder.Two(accumulated(absent: absent), next, absent: absent) }
        }
    }

#endif
