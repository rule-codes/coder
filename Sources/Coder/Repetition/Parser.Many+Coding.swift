#if Repetition
    public import Parser
    import Serializer
    public import Checkpoint

    extension Parser.Many: @retroactive Serializing, Coding
    where
        Source: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
        Element: Coding,
        Element.Input: ~Copyable & ~Escapable,
        Element.Buffer: ~Copyable & ~Escapable
    {

        public typealias Buffer = Element.Buffer
        public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        ) throws(Error) {
            guard minimum >= 0, maximum >= minimum else { throw .invalidBounds }
            guard output.count >= minimum else {
                throw .countTooLow(expected: minimum, got: output.count)
            }
            guard output.count <= maximum else {
                throw .countTooHigh(expected: maximum, got: output.count)
            }
            for index in output.indices {
                do throws(Element.Failure) {
                    try element.serialize(output[index], into: &buffer)
                } catch { throw .element(error) }
            }
        }
    }
#endif
