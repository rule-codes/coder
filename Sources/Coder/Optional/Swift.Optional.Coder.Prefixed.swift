import Binary
public import Byte
public import Coder_Core

extension Swift::Optional.Coder where Wrapped.Input == ArraySlice<Byte>, Wrapped.Buffer == [Byte], Wrapped.Output: Copyable & Escapable {

    public struct Prefixed: Coding {

        public enum Error: Swift::Error {

            case ended

            case unknown(UInt8)

            case wrapped(Wrapped.Failure)
        }

        public typealias Input = ArraySlice<Byte>

        public typealias Output = Wrapped.Output?

        public typealias Buffer = [Byte]

        public typealias Failure = Error

        public let wrapped: Wrapped

        public init(_ wrapped: Wrapped) {
            self.wrapped = wrapped
        }

        public borrowing func parse(_ input: inout ArraySlice<Byte>) throws(Error) -> Wrapped.Output? {
            guard let first = input.first else { throw .ended }
            input.removeFirst()
            guard let present = Bool(bytes: CollectionOfOne(first)) else { throw .unknown(first.bitPattern) }
            guard present else { return nil }
            do throws(Wrapped.Failure) {
                return try wrapped.parse(&input)
            } catch {
                throw .wrapped(error)
            }
        }

        public borrowing func serialize(_ output: Wrapped.Output?, into buffer: inout [Byte]) throws(Error) {
            guard let value = output else { return false.bytes(into: &buffer) }
            true.bytes(into: &buffer)
            do throws(Wrapped.Failure) {
                try wrapped.serialize(value, into: &buffer)
            } catch {
                throw .wrapped(error)
            }
        }
    }
}
