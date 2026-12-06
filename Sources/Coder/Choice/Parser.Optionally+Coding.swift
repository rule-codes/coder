#if Choice
    public import Parser
    import Serializer
    public import Checkpoint

    extension Parser.Optionally: @retroactive Serializing, Coding
    where
        Wrapped: Coding,
        Wrapped.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
        Wrapped.Output: ~Copyable & Escapable,
        Wrapped.Buffer: ~Copyable & ~Escapable
    {

        public typealias Buffer = Wrapped.Buffer
        public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        ) throws(Failure) {
            switch output {
            case .some(let value): try wrapped.serialize(value, into: &buffer)
            case .none: return
            }
        }
    }
#endif
