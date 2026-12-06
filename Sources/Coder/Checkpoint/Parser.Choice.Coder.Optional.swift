#if Checkpoint
    public import Checkpoint

    extension Parser.Choice.Coder {

        public struct Optional<Content: Coding & ~Copyable>: Coding, ~Copyable
        where
            Content.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Content.Output: ~Copyable & Escapable,
            Content.Buffer: ~Copyable & ~Escapable
        {
            public let content: Content
            public let rejected: (Failure) -> Bool
            public init(_ content: consuming Content, rejected: @escaping (Failure) -> Bool) {
                self.content = content
                self.rejected = rejected
            }
        }
    }

    extension Parser.Choice.Coder.Optional
    where
        Content: ~Copyable,
        Content.Input: ~Copyable & ~Escapable,
        Content.Output: ~Copyable,
        Content.Buffer: ~Copyable & ~Escapable
    {
        public typealias Input = Content.Input

        public typealias Output = Content.Output?

        public typealias Buffer = Content.Buffer

        public typealias Failure = Content.Failure

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let checkpoint = input.checkpoint
            do throws(Failure) { return try content.parse(&input) } catch {
                guard rejected(error) else { throw error }
                input.seek(to: checkpoint)
                return nil
            }
        }

        public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        )
            throws(Failure)
        {
            switch output {
            case .none: return
            case .some(let value): try content.serialize(value, into: &buffer)
            }
        }
    }
    extension Parser.Choice.Coder.Optional: Copyable
    where
        Content: Coding & Copyable,
        Content.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
        Content.Output: ~Copyable,
        Content.Buffer: ~Copyable & ~Escapable
    {}

    extension Coding
    where
        Self: ~Copyable,
        Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
        Output: ~Copyable & Escapable,
        Buffer: ~Copyable & ~Escapable
    {
        public consuming func optional(
            rejected: @escaping (Failure) -> Bool
        ) -> Parser.Choice.Coder.Optional<Self> {
            .init(self, rejected: rejected)
        }
    }
#endif
