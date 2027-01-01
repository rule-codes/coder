extension Coder {

    public struct Refusal: Swift::Error, Hashable {
        public let expected: Swift::String
        public let found: Swift::String

        @inlinable
        public init(expected: Swift::String, found: Swift::String) {
            self.expected = expected
            self.found = found
        }
    }
}

extension Coder.Refusal {

    public init(expected: Swift::String, text: Swift::String) {
        self.init(expected: expected, found: "\"\(text)\"")
    }

    public init(expected: Swift::String, text: Swift::String, reason: some Swift::Error) {
        self.init(expected: expected, found: "\"\(text)\" (\(reason))")
    }
}
