import Binary
public import Byte
public import Cardinal

extension Cardinal {

    public struct Coder: Coding, Sendable {
        public let least: Cardinal

        public init(least: Cardinal = .one) {
            self.least = least
        }
    }
}

extension Cardinal.Coder {
    public typealias Input = ArraySlice<Byte>

    public typealias Output = Cardinal

    public typealias Buffer = [Byte]

    public typealias Failure = Cardinal.Coder.Error

    public borrowing func parse(_ input: inout ArraySlice<Byte>) throws(Cardinal.Coder.Error) -> Cardinal {
        guard input.count >= 8, let value = UInt64(bytes: input.prefix(8), endianness: .little) else {
            throw .ended
        }
        input.removeFirst(8)
        let room = UInt64(input.count) / UInt64(Swift.max(Int(clamping: least), 1))
        guard value <= room else { throw .exceeds }
        return Cardinal(UInt(value))
    }

    public borrowing func serialize(_ output: Cardinal, into buffer: inout [Byte]) {
        output.bytes(into: &buffer, endianness: .little)
    }
}

extension Cardinal.Coder: Swift.Equatable {}
extension Cardinal.Coder: Swift.Hashable {}
