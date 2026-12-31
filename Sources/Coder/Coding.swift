public import Parser
public import Serializer

public protocol Coding: Parsing, Serializing, ~Copyable
where Input: ~Copyable & ~Escapable, Output: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
    @Coder.Builder<Input, Buffer>
    var body: Body { borrowing get }

    borrowing func omits(_ output: borrowing Output) -> Bool
}

extension Coding
where Self: ~Copyable, Input: ~Copyable & ~Escapable, Output: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {

    @inlinable
    public borrowing func omits(_ output: borrowing Output) -> Bool { false }
}

extension Coding
where
    Self: ~Copyable,
    Input: ~Copyable & ~Escapable,
    Output: ~Copyable & ~Escapable,
    Buffer: ~Copyable & ~Escapable,
    Body == Never
{
    public var body: Never {
        borrowing get {
            fatalError("\(Self.self) is a leaf coder: implement parse and serialize directly")
        }
    }
}
