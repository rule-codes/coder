import Binary
public import Byte
import Cardinal
public import Coder_Core

extension Swift::String.Coder {

    public struct Prefixed: Coding, Sendable {

        public typealias Input = ArraySlice<Byte>

        public typealias Output = Swift::String

        public typealias Buffer = [Byte]

        public typealias Failure = Swift::String.Coder.Prefixed.Error

        public init() {}

        public borrowing func parse(_ input: inout ArraySlice<Byte>) throws(Swift::String.Coder.Prefixed.Error) -> Swift::String {
            let count: Cardinal
            do throws(Cardinal.Coder.Error) {
                count = try Cardinal.Coder().parse(&input)
            } catch {
                throw .count(error)
            }
            let length = Int(bitPattern: count.rawValue)
            let units = input.prefix(length).map { byte in byte.bitPattern }
            input.removeFirst(length)
            guard let text = Swift::String(validating: units, as: Swift::UTF8.self) else { throw .invalid }
            return text
        }

        public borrowing func serialize(_ output: Swift::String, into buffer: inout [Byte]) {
            Cardinal(UInt(output.utf8.count)).bytes(into: &buffer, endianness: .little)
            for unit in output.utf8 { buffer.append(Byte(bitPattern: unit)) }
        }
    }
}
