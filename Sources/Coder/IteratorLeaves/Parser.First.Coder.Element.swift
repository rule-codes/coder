#if IteratorLeaves
    public import Iterator
    public import Parser
    import Serializer

    extension Parser.First.Coder {

        public struct Element<
            Input: Iterator.`Protocol` & ~Copyable & ~Escapable,
            OutputBuffer: RangeReplaceableCollection
        >: Coding
        where
            Input.Element: Copyable & Escapable,
            Input.Failure == Never,
            OutputBuffer.Element == Input.Element
        {
            @inlinable
            public init() {}
        }
    }

    extension Parser.First.Coder.Element
    where
        Input: ~Copyable & ~Escapable
    {
        public typealias Buffer = OutputBuffer

        public typealias Output = Input.Element

        public typealias Failure = Parser.First.Error

        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Input.Element {
            try Parser.First.Element<Input>().parse(&input)
        }

        @inlinable
        public borrowing func serialize(
            _ output: Input.Element,
            into buffer: inout OutputBuffer
        ) {
            buffer.append(output)
        }
    }
#endif
