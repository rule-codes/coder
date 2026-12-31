extension Coder {

    public struct Name: Sendable, Hashable {
        public let text: Swift::String
        public let number: Int64?

        @inlinable
        public init(_ text: Swift::String, number: Int64? = nil) {
            self.text = text
            self.number = number
        }
    }
}
