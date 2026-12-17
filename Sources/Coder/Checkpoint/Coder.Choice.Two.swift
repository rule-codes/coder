#if Checkpoint
    public import Checkpoint
    public import Parser
    import Serializer

    extension Coder.Choice {

        public struct Two<P0: Coding, P1: Coding>: Coding
        where
            P0.Input == P1.Input,
            P0.Output == P1.Output,
            P0.Buffer == P1.Buffer,
            P0.Failure == P1.Failure,
            P0.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            P1.Input: ~Copyable & ~Escapable,
            P0.Output: ~Copyable & Escapable,
            P1.Output: ~Copyable & Escapable,
            P0.Buffer: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            P1.Buffer: ~Copyable & ~Escapable,
            P0.Failure: Equatable
        {
            @usableFromInline
            let choice: Coder.Choice.Owned<P0, P1>

            @inlinable
            public init(_ p0: P0, _ p1: P1, absent: P0.Failure) {
                self.choice = .init(p0, p1, absent: absent)
            }
        }
    }

    extension Coder.Choice.Two
    where
        P0.Input: ~Copyable & ~Escapable,
        P1.Input: ~Copyable & ~Escapable,
        P0.Output: ~Copyable,
        P1.Output: ~Copyable,
        P0.Buffer: ~Copyable & ~Escapable,
        P1.Buffer: ~Copyable & ~Escapable
    {
        public typealias Input = P0.Input

        public typealias Output = P0.Output

        public typealias Buffer = P0.Buffer

        public typealias Failure = P0.Failure

        public var p0: P0 { choice.p0 }

        public var p1: P1 { choice.p1 }

        public var absent: Failure { choice.absent }

        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            try choice.parse(&input)
        }

        @inlinable
        public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        )
            throws(Failure)
        {
            try choice.serialize(output, into: &buffer)
        }
    }
#endif
