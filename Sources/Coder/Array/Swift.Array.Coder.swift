import Binary
public import Byte
public import Cardinal
public import Coder_Core

extension Swift::Array where Element: Coding, Element.Input == ArraySlice<Byte>, Element.Buffer == [Byte], Element.Output: Copyable & Escapable {

    public struct Coder: Coding {

        public enum Error: Swift::Error {

            case count(Cardinal.Coder.Error)

            case element(Element.Failure)
        }

        public typealias Input = ArraySlice<Byte>

        public typealias Output = [Element.Output]

        public typealias Buffer = [Byte]

        public typealias Failure = Error

        public let element: Element

        public let least: Cardinal

        public init(_ element: Element, least: Cardinal = .one) {
            self.element = element
            self.least = least
        }

        public borrowing func parse(_ input: inout ArraySlice<Byte>) throws(Error) -> [Element.Output] {
            let count: Cardinal
            do throws(Cardinal.Coder.Error) {
                count = try Cardinal.Coder(least: least).parse(&input)
            } catch {
                throw .count(error)
            }
            let length = Int(bitPattern: count.rawValue)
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

        public borrowing func serialize(_ output: [Element.Output], into buffer: inout [Byte]) throws(Error) {
            Cardinal(UInt(output.count)).bytes(into: &buffer, endianness: .little)
            for value in output {
                do throws(Element.Failure) {
                    try element.serialize(value, into: &buffer)
                } catch {
                    throw .element(error)
                }
            }
        }
    }
}
