extension Coder {

    public struct Text<Value> {

        public let text: Swift::String

        public let value: Value?

        @inlinable
        public init<Failure: Swift::Error>(_ text: Swift::String, read: (Swift::String) throws(Failure) -> Value) {
            self.text = text
            do throws(Failure) {
                self.value = try read(text)
            } catch {
                self.value = nil
            }
        }

        @inlinable
        public init<Failure: Swift::Error>(_ value: Value, write: (Value) throws(Failure) -> Swift::String) throws(Failure) {
            self.text = try write(value)
            self.value = value
        }
    }
}

extension Coder.Text: Sendable where Value: Sendable {}

extension Coder.Text: Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.text == rhs.text }
}

extension Coder.Text: Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) { hasher.combine(text) }
}

extension Coder.Text: CustomStringConvertible {

    @inlinable
    public var description: Swift::String { text }
}
