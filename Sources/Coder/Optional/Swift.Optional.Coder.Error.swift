extension Swift::Optional.Coder
where
    Wrapped.Input: ~Copyable & ~Escapable,
    Wrapped.Output: ~Copyable,
    Wrapped.Buffer: ~Copyable & ~Escapable
{
    public enum Error: Swift::Error, Equatable {

        case missingValue

        case unexpectedValue
    }
}
