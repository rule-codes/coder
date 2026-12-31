#if Checkpoint
    public import Checkpoint
    public import Parser
    import Serializer

    extension Coder.Choice {

        public struct Sequence<
            Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Output: ~Copyable & Escapable,
            Buffer: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
            Failure: Swift::Error & Equatable,
            Body: Coding
        >: Coding
        where
            Body.Input == Input,
            Body.Output == Output,
            Body.Buffer == Buffer,
            Body.Failure == Failure
        {

            public let body: Body

            public let absent: Failure

            @inlinable
            public init<Count: Coder.Choice.Balanced.`Protocol`>(
                absent: Failure,
                @Coder.Choice.Builder<Input, Output, Buffer, Failure> _ build: () -> Count
            ) where Count.Folded == Body {
                self.absent = absent
                self.body = build().folded(absent: absent)
            }
        }
    }

    extension Coder.Choice.Sequence
    where Input: ~Copyable & ~Escapable, Output: ~Copyable, Buffer: ~Copyable & ~Escapable {
        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let checkpoint = input.checkpoint
            do throws(Failure) { return try body.parse(&input) } catch {
                if error == absent { input.seek(to: checkpoint) }
                throw error
            }
        }

        @inlinable
        public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        )
            throws(Failure)
        {
            let checkpoint = buffer.checkpoint
            do throws(Failure) { try body.serialize(output, into: &buffer) } catch {
                if error == absent { buffer.seek(to: checkpoint) }
                throw error
            }
        }
    }

    extension Coder.Choice.Sequence: Swift.Sendable
    where
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable,
        Buffer: ~Copyable & ~Escapable,
        Failure: Swift.Sendable,
        Body: Swift.Sendable
    {}

    extension Coder.Choice.Sequence: Swift.Equatable
    where
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable,
        Buffer: ~Copyable & ~Escapable,
        Failure: Swift.Equatable,
        Body: Swift.Equatable
    {}

    extension Coder.Choice.Sequence: Swift.Hashable
    where
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable,
        Buffer: ~Copyable & ~Escapable,
        Failure: Swift.Hashable,
        Body: Swift.Hashable
    {}

#endif
