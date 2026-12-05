public import Parser
public import Serializer

public protocol Coding: Parsing, Serializing, ~Copyable
where Input: ~Copyable & ~Escapable, Output: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
    @Builder<Input, Buffer>
    var body: Body { borrowing get }
}

extension Coding
where
    Self: ~Copyable,
    Input: ~Copyable & ~Escapable,
    Output: ~Copyable & ~Escapable,
    Buffer: ~Copyable & ~Escapable,
    Body == Never
{
    // Not @inlinable: a conforming module's copy of the inlined read accessor had no body, and Swift 6.4.3 with
    // assertions (Windows) stops on it.
    public var body: Never {
        borrowing get {
            fatalError("\(Self.self) is a leaf coder: implement parse and serialize directly")
        }
    }
}
