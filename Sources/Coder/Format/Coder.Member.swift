public import Parser
public import Serializer

extension Coder {

    public struct Member<Format: Coder.Format, Value: Coding>
    where
        Format.Input: ~Copyable & ~Escapable,
        Format.Buffer: ~Copyable & ~Escapable,
        Format.Reading: ~Copyable,
        Format.Writing: ~Copyable,
        Value.Input: ~Copyable & ~Escapable,
        Value.Buffer: ~Copyable & ~Escapable,
        Value.Output: ~Copyable & Escapable,
        Value.Input == Format.Input,
        Value.Buffer == Format.Buffer,
        Value.Failure == Format.Failure
    {
        public let name: Coder.Name
        public let value: Value

        @inlinable
        public init(_ name: Coder.Name, _ value: Value) {
            self.name = name
            self.value = value
        }
    }
}

extension Coder.Member
where
    Format.Input: ~Copyable & ~Escapable,
    Format.Buffer: ~Copyable & ~Escapable,
    Format.Reading: ~Copyable,
    Format.Writing: ~Copyable,
    Value.Input: ~Copyable & ~Escapable,
    Value.Buffer: ~Copyable & ~Escapable,
    Value.Output: ~Copyable & Escapable
{
    @inlinable
    public func read(
        _ key: borrowing Format.Key,
        from input: inout Format.Input,
        into slot: inout Value.Output?
    ) throws(Format.Failure) -> Bool {
        guard Format.matches(key, name) else { return false }
        if slot != nil, let failure = Format.repeated(name, at: input) { throw failure }
        do throws(Format.Failure) {
            slot = try value.parse(&input)
        } catch {
            throw Format.failure(error, under: name, at: input)
        }
        return true
    }

    @inlinable
    public func resolve(
        _ slot: consuming Value.Output?,
        absent: @autoclosure () -> Value.Output? = nil,
        at input: borrowing Format.Input
    ) throws(Format.Failure) -> Value.Output {
        if let output = consume slot { return output }
        if let output = absent() { return output }
        throw Format.missing(name, at: input)
    }

    @inlinable
    public func omits(_ output: borrowing Value.Output) -> Bool { value.omits(output) }

    @inlinable
    public func write(
        _ output: borrowing Value.Output,
        _ writing: inout Format.Writing,
        into buffer: inout Format.Buffer
    ) throws(Format.Failure) {
        guard !value.omits(output) else { return }
        try Format.write(name, &writing, into: &buffer)
        do throws(Format.Failure) {
            try value.serialize(output, into: &buffer)
        } catch {
            throw Format.failure(error, under: name)
        }
    }
}

extension Coder.Member: Sendable
where
    Format.Input: ~Copyable & ~Escapable,
    Format.Buffer: ~Copyable & ~Escapable,
    Format.Reading: ~Copyable,
    Format.Writing: ~Copyable,
    Value.Input: ~Copyable & ~Escapable,
    Value.Buffer: ~Copyable & ~Escapable,
    Value.Output: ~Copyable & Escapable,
    Value: Sendable
{}

extension Coder.Member: Swift.Equatable
where
    Format.Input: ~Copyable & ~Escapable,
    Format.Buffer: ~Copyable & ~Escapable,
    Format.Reading: ~Copyable,
    Format.Writing: ~Copyable,
    Value.Input: ~Copyable & ~Escapable,
    Value.Buffer: ~Copyable & ~Escapable,
    Value.Output: ~Copyable & Escapable,
    Value: Swift.Equatable
{}

extension Coder.Member: Swift.Hashable
where
    Format.Input: ~Copyable & ~Escapable,
    Format.Buffer: ~Copyable & ~Escapable,
    Format.Reading: ~Copyable,
    Format.Writing: ~Copyable,
    Value.Input: ~Copyable & ~Escapable,
    Value.Buffer: ~Copyable & ~Escapable,
    Value.Output: ~Copyable & Escapable,
    Value: Swift.Hashable
{}
