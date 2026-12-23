#if Always
    public import Always

    extension Always where Value == Void {

        public struct Coder<Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable>: Coding {
            public init() {}
        }
        public func coder<Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable>(
            for input: Input.Type = Input.self,
            into buffer: Buffer.Type = Buffer.self
        ) -> Coder<Input, Buffer> { .init() }
    }

    extension Always.Coder
    where
        Input: ~Copyable & ~Escapable,
        Buffer: ~Copyable & ~Escapable
    {
        public typealias Output = Void

        public typealias Failure = Never

        public borrowing func parse(_ input: inout Input) {}

        public borrowing func serialize(_ output: Void, into buffer: inout Buffer) {}
    }

    extension Coder::Coder.Builder
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
        public static func buildExpression(
            _ unit: Always<Void>
        ) -> Always<Void>.Coder<Input, Buffer> {
            .init()
        }
    }

    extension Always.Coder: Swift.Sendable
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {}
    extension Always.Coder: Swift.Equatable
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {}
    extension Always.Coder: Swift.Hashable
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {}
#endif
