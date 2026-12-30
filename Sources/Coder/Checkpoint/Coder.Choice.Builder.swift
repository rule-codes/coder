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
        >: Coder.Choice.Balanced.Building {}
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
        ) -> Coder.Choice.Balanced.Leaf<C>
        where
            C.Input == Input,
            C.Output == Output,
            C.Buffer == Buffer,
            C.Failure == Failure,
            C.Input: ~Copyable & ~Escapable,
            C.Output: ~Copyable & Escapable,
            C.Buffer: ~Copyable & ~Escapable
        {
            .init(coder)
        }

        @inlinable
        public static func buildPartialBlock<Next>(
            first next: Next
        ) -> Coder.Choice.Balanced.Top<Next> {
            .init(next)
        }

        @inlinable
        public static func buildPartialBlock<Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Vacant<Higher>,
            next: Next
        ) -> Coder.Choice.Balanced.Full<Next, Higher> {
            .init(next, count.higher)
        }
    }

    extension Coder.Choice.Builder: Swift.Sendable where Input: Swift.Sendable, Output: Swift.Sendable, Buffer: Swift.Sendable, Failure: Swift.Sendable {}
    extension Coder.Choice.Builder: Swift.Equatable where Input: Swift.Equatable, Output: Swift.Equatable, Buffer: Swift.Equatable, Failure: Swift.Equatable {}
    extension Coder.Choice.Builder: Swift.Hashable where Input: Swift.Hashable, Output: Swift.Hashable, Buffer: Swift.Hashable, Failure: Swift.Hashable {}
#endif
