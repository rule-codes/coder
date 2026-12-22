import Binary
public import Byte
import Cardinal

extension Swift::String.Coder {

    public struct Prefixed: Coding, Sendable {
        public init() {}
    }
}

extension Swift::String.Coder.Prefixed {
    public typealias Input = ArraySlice<Byte>

    public typealias Output = Swift::String

    public typealias Buffer = [Byte]

    public typealias Failure = Swift::String.Coder.Prefixed.Error

    public borrowing func parse(_ input: inout ArraySlice<Byte>) throws(Swift::String.Coder.Prefixed.Error) -> Swift::String {
        let count: Cardinal
        do throws(Cardinal.Coder.Error) {
            count = try Cardinal.Coder().parse(&input)
        } catch {
            throw .count(error)
        }
        let length = Int(bitPattern: count)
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

extension Swift::String.Coder.Prefixed: Swift.Equatable {}
extension Swift::String.Coder.Prefixed: Swift.Hashable {}
