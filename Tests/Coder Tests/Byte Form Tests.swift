import Byte
import Cardinal
import Coder
import Testing

enum `Byte Form Tests` {
    enum Failure: Swift::Error, Equatable {
        case ended
        case odd
    }

    struct Even: Coding {
        typealias Input = ArraySlice<Byte>
        typealias Output = UInt8
        typealias Buffer = [Byte]

        func parse(_ input: inout ArraySlice<Byte>) throws(Failure) -> UInt8 {
            let value = try Small().parse(&input)
            guard value.isMultiple(of: 2) else { throw .odd }
            return value
        }

        func serialize(_ output: UInt8, into buffer: inout [Byte]) throws(Failure) {
            guard output.isMultiple(of: 2) else { throw .odd }
            try Small().serialize(output, into: &buffer)
        }
    }

    struct Small: Coding {
        typealias Input = ArraySlice<Byte>
        typealias Output = UInt8
        typealias Buffer = [Byte]

        func parse(_ input: inout ArraySlice<Byte>) throws(Failure) -> UInt8 {
            guard let first = input.first else { throw .ended }
            input.removeFirst()
            return first.bitPattern
        }

        func serialize(_ output: UInt8, into buffer: inout [Byte]) throws(Failure) {
            buffer.append(Byte(bitPattern: output))
        }
    }

    static func bytes(_ values: [UInt8]) -> [Byte] {
        values.map { value in Byte(bitPattern: value) }
    }
}

extension `Byte Form Tests` {
    @Suite
    struct `Counts, counted text, counted arrays and flagged optionals have fixed byte forms` {}
}

extension `Byte Form Tests`.`Counts, counted text, counted arrays and flagged optionals have fixed byte forms` {
    typealias Tests = `Byte Form Tests`

    @Test
    func `A count is eight bytes, little-endian`() throws {
        var buffer: [Byte] = []
        Cardinal.Coder().serialize(Cardinal(0x0102), into: &buffer)
        #expect(buffer == Tests.bytes([0x02, 0x01, 0, 0, 0, 0, 0, 0]))
        var input = (buffer + Tests.bytes(Array(repeating: 9, count: 0x0102)))[...]
        #expect(try Cardinal.Coder().parse(&input) == Cardinal(0x0102))
        #expect(input.count == 0x0102)
    }

    @Test
    func `A count of zero needs no bytes after it`() throws {
        var input = Tests.bytes([0, 0, 0, 0, 0, 0, 0, 0])[...]
        #expect(try Cardinal.Coder().parse(&input) == .zero)
        #expect(input.isEmpty)
    }

    @Test
    func `A count beyond what the bytes left can hold, at the least size given, is refused`() {
        var short = Tests.bytes([2, 0, 0, 0, 0, 0, 0, 0, 9])[...]
        #expect(throws: Cardinal.Coder.Error.exceeds) { try Cardinal.Coder().parse(&short) }
        var wide = Tests.bytes([1, 0, 0, 0, 0, 0, 0, 0, 9])[...]
        #expect(throws: Cardinal.Coder.Error.exceeds) { try Cardinal.Coder(least: 2).parse(&wide) }
        var ended = Tests.bytes([1, 0, 0])[...]
        #expect(throws: Cardinal.Coder.Error.ended) { try Cardinal.Coder().parse(&ended) }
    }

    @Test
    func `A text is its count of UTF-8 bytes and those bytes`() throws {
        var empty: [Byte] = []
        Swift.String.Coder.Prefixed().serialize("", into: &empty)
        #expect(empty == Tests.bytes([0, 0, 0, 0, 0, 0, 0, 0]))
        var accented: [Byte] = []
        Swift.String.Coder.Prefixed().serialize("aé", into: &accented)
        #expect(accented == Tests.bytes([3, 0, 0, 0, 0, 0, 0, 0, 0x61, 0xC3, 0xA9]))
        var input = accented[...]
        #expect(try Swift.String.Coder.Prefixed().parse(&input) == "aé")
        #expect(input.isEmpty)
    }

    @Test
    func `A text that is not UTF-8, or longer than the bytes left, is refused`() {
        var invalid = Tests.bytes([1, 0, 0, 0, 0, 0, 0, 0, 0xFF])[...]
        #expect(throws: Swift.String.Coder.Prefixed.Error.invalid) { try Swift.String.Coder.Prefixed().parse(&invalid) }
        var long = Tests.bytes([5, 0, 0, 0, 0, 0, 0, 0, 0x61])[...]
        #expect(throws: Swift.String.Coder.Prefixed.Error.count(.exceeds)) { try Swift.String.Coder.Prefixed().parse(&long) }
    }

    @Test
    func `An array is its count and each value`() throws {
        let coder = Swift::Array<Tests.Small>.Coder(Tests.Small())
        var empty: [Byte] = []
        try coder.serialize([], into: &empty)
        #expect(empty == Tests.bytes([0, 0, 0, 0, 0, 0, 0, 0]))
        var two: [Byte] = []
        try coder.serialize([7, 8], into: &two)
        #expect(two == Tests.bytes([2, 0, 0, 0, 0, 0, 0, 0, 7, 8]))
        var input = two[...]
        #expect(try coder.parse(&input) == [7, 8])
        #expect(input.isEmpty)
    }

    @Test
    func `An array whose count the bytes left cannot hold is refused before any value is read`() {
        let coder = Swift::Array<Tests.Small>.Coder(Tests.Small(), least: 2)
        var input = Tests.bytes([1, 0, 0, 0, 0, 0, 0, 0, 7])[...]
        do throws(Swift::Array<Tests.Small>.Coder.Error) {
            _ = try coder.parse(&input)
            Issue.record("a count of one value of two bytes was read from one byte")
        } catch {
            guard case .count(.exceeds) = error else {
                Issue.record("\(error)")
                return
            }
        }
    }

    @Test
    func `An array of values shorter than the least size is refused and writes nothing`() {
        let nothing = Coder::Coder.Witness<ArraySlice<Byte>, Void, [Byte], Tests.Failure>(
            parse: { _ throws(Tests.Failure) in },
            serialize: { _, _ throws(Tests.Failure) in }
        )
        var buffer = Tests.bytes([9])
        do throws(Swift::Array<Coder::Coder.Witness<ArraySlice<Byte>, Void, [Byte], Tests.Failure>>.Coder.Error) {
            try [Coder::Coder.Witness<ArraySlice<Byte>, Void, [Byte], Tests.Failure>].Coder(nothing, least: .zero).serialize([(), ()], into: &buffer)
            Issue.record("values that wrote no byte were accepted")
        } catch {
            guard case .count(.exceeds) = error else {
                Issue.record("\(error)")
                return
            }
        }
        #expect(buffer == Tests.bytes([9]))
    }

    @Test
    func `A value that an array or an optional holds gives its own failure, reading and printing`() {
        typealias Array = Swift::Array<Tests.Even>.Coder
        typealias Optional = Swift::Optional<Tests.Even>.Coder.Prefixed
        var counted = Tests.bytes([2, 0, 0, 0, 0, 0, 0, 0, 2, 3])[...]
        var flagged = Tests.bytes([1, 3])[...]
        var buffer: [Byte] = []
        #expect { try Array(Tests.Even()).parse(&counted) } throws: { error in
            if case Array.Error.element(.odd) = error { true } else { false }
        }
        #expect { try Array(Tests.Even()).serialize([2, 3], into: &buffer) } throws: { error in
            if case Array.Error.element(.odd) = error { true } else { false }
        }
        #expect { try Optional(Tests.Even()).parse(&flagged) } throws: { error in
            if case Optional.Error.wrapped(.odd) = error { true } else { false }
        }
        #expect { try Optional(Tests.Even()).serialize(3, into: &buffer) } throws: { error in
            if case Optional.Error.wrapped(.odd) = error { true } else { false }
        }
    }

    @Test
    func `An array of a value that empties the buffer is refused`() {
        typealias Emptying = Coder::Coder.Witness<ArraySlice<Byte>, Void, [Byte], Tests.Failure>
        let emptying = Emptying(
            parse: { _ throws(Tests.Failure) in },
            serialize: { _, buffer throws(Tests.Failure) in buffer.removeAll() }
        )
        var buffer = Tests.bytes([9])
        do throws(Swift::Array<Emptying>.Coder.Error) {
            try [Emptying].Coder(emptying).serialize([()], into: &buffer)
            Issue.record("a value that took bytes away was accepted")
        } catch {
            guard case .count(.exceeds) = error else {
                Issue.record("\(error)")
                return
            }
        }
        #expect(buffer.isEmpty)
    }

    @Test
    func `An optional is 0 for nil, or 1 and its value`() throws {
        let coder = Swift::Optional<Tests.Small>.Coder.Prefixed(Tests.Small())
        var none: [Byte] = []
        try coder.serialize(nil, into: &none)
        #expect(none == Tests.bytes([0]))
        var some: [Byte] = []
        try coder.serialize(7, into: &some)
        #expect(some == Tests.bytes([1, 7]))
        var input = (none + some)[...]
        #expect(try coder.parse(&input) == nil)
        #expect(try coder.parse(&input) == 7)
        #expect(input.isEmpty)
    }

    @Test
    func `A flag that is neither 0 nor 1, or no flag at all, is refused`() {
        let coder = Swift::Optional<Tests.Small>.Coder.Prefixed(Tests.Small())
        var unknown = Tests.bytes([2, 7])[...]
        do throws(Swift::Optional<Tests.Small>.Coder.Prefixed.Error) {
            _ = try coder.parse(&unknown)
            Issue.record("a flag of 2 was read")
        } catch {
            guard case .unknown(2) = error else {
                Issue.record("\(error)")
                return
            }
        }
        var ended: ArraySlice<Byte> = []
        do throws(Swift::Optional<Tests.Small>.Coder.Prefixed.Error) {
            _ = try coder.parse(&ended)
            Issue.record("a flag was read from no bytes")
        } catch {
            guard case .ended = error else {
                Issue.record("\(error)")
                return
            }
        }
    }
}
