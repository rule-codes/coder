extension Coding
where
    Self: ~Copyable,
    Input: Swift::Collection,
    Output: ~Copyable & Escapable,
    Buffer: ~Copyable & ~Escapable
{

    /// Parses all of `input`, and throws `failure` when input is left over.
    public borrowing func parse(
        _ input: consuming Input,
        or failure: Failure
    ) throws(Failure) -> Output {
        var cursor = input
        let output = try parse(&cursor)
        guard cursor.isEmpty else { throw failure }
        return output
    }

    @available(*, deprecated, renamed: "parse(_:or:)")
    public borrowing func parseAll(
        _ input: consuming Input,
        or failure: Failure
    ) throws(Failure) -> Output {
        try parse(input, or: failure)
    }
}
