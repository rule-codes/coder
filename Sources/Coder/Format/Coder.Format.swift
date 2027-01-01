public import Cardinal

extension Coder {

    public protocol Format {
        associatedtype Input: ~Copyable & ~Escapable
        associatedtype Buffer: ~Copyable & ~Escapable
        associatedtype Failure: Swift::Error

        associatedtype Key
        associatedtype Reading: ~Copyable
        associatedtype Writing: ~Copyable

        static func reading(_ input: inout Input) throws(Failure) -> Reading

        static func key(_ reading: inout Reading, from input: inout Input) throws(Failure) -> Key?

        static func name(_ input: inout Input) throws(Failure) -> Key?

        static func matches(_ key: borrowing Key, _ name: borrowing Coder.Name) -> Bool

        static func skip(_ input: inout Input) throws(Failure)

        static func unknown(_ name: Swift::String, at input: borrowing Input) -> Failure

        static func missing(_ name: borrowing Coder.Name, at input: borrowing Input) -> Failure

        static func repeated(_ name: borrowing Coder.Name, at input: borrowing Input) -> Failure?

        static func failure(_ failure: Failure, under name: borrowing Coder.Name, at input: borrowing Input) -> Failure

        static func failure(_ failure: Failure, under name: borrowing Coder.Name) -> Failure

        static var isCounted: Bool { get }

        static func writing(count: Cardinal, into buffer: inout Buffer) throws(Failure) -> Writing

        static func write(_ name: borrowing Coder.Name, _ writing: inout Writing, into buffer: inout Buffer) throws(Failure)

        static func write(_ name: borrowing Coder.Name, into buffer: inout Buffer) throws(Failure)

        static func end(_ writing: consuming Writing, into buffer: inout Buffer) throws(Failure)
    }
}

extension Coder.Format where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable, Reading: ~Copyable, Writing: ~Copyable {

    @inlinable
    public static func repeated(_ name: borrowing Coder.Name, at input: borrowing Input) -> Failure? { nil }

    @inlinable
    public static func failure(_ failure: Failure, under name: borrowing Coder.Name) -> Failure { failure }
}

extension Coder.Format where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable, Reading: ~Copyable, Writing: ~Copyable {

    public typealias Part<Value: Coding> = Coder.Member<Self, Value>
    where
        Value.Input: ~Copyable & ~Escapable,
        Value.Buffer: ~Copyable & ~Escapable,
        Value.Output: ~Copyable & Escapable,
        Value.Input == Input,
        Value.Buffer == Buffer,
        Value.Failure == Failure
}
