import Binary
public import Byte
public import Cardinal

extension Swift::Array where Element: Coding, Element.Input == ArraySlice<Byte>, Element.Buffer == [Byte], Element.Output: Copyable & Escapable {
    public struct Coder: Coding {
        public let element: Element

        public let least: Cardinal

        public init(_ element: Element, least: Cardinal = .one) {
            self.element = element
            self.least = least
        }
    }
}

extension Swift::Array.Coder {
    public typealias Input = ArraySlice<Byte>

    public typealias Output = [Element.Output]

    public typealias Buffer = [Byte]

    public typealias Failure = Swift::Array<Element>.Coder.Error

    public borrowing func parse(_ input: inout ArraySlice<Byte>) throws(Swift::Array<Element>.Coder.Error) -> [Element.Output] {
        let count: Cardinal
        do throws(Cardinal.Coder.Error) {
            count = try Cardinal.Coder(least: least).parse(&input)
        } catch {
            throw .count(error)
        }
        let length = Swift.max(Int(clamping: count), 0)
        var values: [Element.Output] = []
        values.reserveCapacity(length)
        for _ in 0..<length {
            do throws(Element.Failure) {
                values.append(try element.parse(&input))
            } catch {
                throw .element(error)
            }
        }
        return values
    }

    public borrowing func serialize(_ output: [Element.Output], into buffer: inout [Byte]) throws(Swift::Array<Element>.Coder.Error) {
        let start = buffer.count
        let width = Swift.max(Int(clamping: least), 1)
        Cardinal(UInt(output.count)).bytes(into: &buffer, endianness: .little)
        for value in output {
            let before = buffer.count
            do throws(Element.Failure) {
                try element.serialize(value, into: &buffer)
            } catch {
                throw .element(error)
            }
            guard buffer.count - before >= width else {
                while buffer.count > start { buffer.removeLast() }
                throw .count(.exceeds)
            }
        }
    }
}
