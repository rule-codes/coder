#if Macros
    import Cardinal
    import Coder

    enum Notation {
        struct Failure: Swift.Error, Equatable {
            let message: String
        }

        struct Reader {
            var rest: Substring
            init(_ text: String) { rest = text[...] }
            var isAtEnd: Bool { rest.isEmpty }

            mutating func take(_ character: Character) -> Bool {
                guard rest.first == character else { return false }
                rest.removeFirst()
                return true
            }

            mutating func word() throws(Failure) -> String {
                let word = rest.prefix { !"=;()".contains($0) }
                rest = rest[word.endIndex...]
                return String(word)
            }
        }

        protocol Coded {
            static func parse(_ input: inout Reader) throws(Failure) -> Self
            static func serialize(_ output: borrowing Self, into buffer: inout String) throws(Failure)
        }
    }

    extension Notation {
        enum Format: Coder.Format {
            typealias Input = Reader
            typealias Buffer = String
            typealias Key = String

            static func reading(_ input: inout Reader) throws(Failure) {
                guard input.take("(") else { throw Failure(message: "expected (") }
            }
            static func key(_ reading: inout Void, from input: inout Reader) throws(Failure) -> String? {
                _ = input.take(";")
                guard !input.take(")") else { return nil }
                let key = try input.word()
                guard input.take("=") else { throw Failure(message: "expected =") }
                return key
            }
            static func name(_ input: inout Reader) throws(Failure) -> String? { input.rest.first == "(" ? nil : try input.word() }
            static func matches(_ key: borrowing String, _ name: borrowing Coder.Name) -> Bool { copy key == name.text }
            static func skip(_ input: inout Reader) throws(Failure) {
                guard input.take("(") else {
                    _ = try input.word()
                    return
                }
                while !input.take(")") {
                    _ = input.take(";")
                    _ = try input.word()
                    if input.take("=") { try skip(&input) }
                }
            }
            static func unknown(_ name: String, at input: borrowing Reader) -> Failure { Failure(message: "unknown \(name)") }
            static func missing(_ name: borrowing Coder.Name, at input: borrowing Reader) -> Failure { Failure(message: "missing \(name.text)") }
            static func failure(_ failure: Failure, under name: borrowing Coder.Name, at input: borrowing Reader) -> Failure {
                Failure(message: "\(name.text): \(failure.message)")
            }
            static func failure(_ failure: Failure, under name: borrowing Coder.Name) -> Failure {
                Failure(message: "\(name.text): \(failure.message)")
            }
            static var isCounted: Bool { false }
            static func writing(count: Cardinal, into buffer: inout String) throws(Failure) { buffer += "(" }
            static func write(_ name: borrowing Coder.Name, _ writing: inout Void, into buffer: inout String) throws(Failure) { buffer += name.text + "=" }
            static func write(_ name: borrowing Coder.Name, into buffer: inout String) throws(Failure) { buffer += name.text }
            static func end(_ writing: consuming Void, into buffer: inout String) throws(Failure) { buffer += ")" }

            struct Codec<Value: Notation.Coded>: Coding {
                typealias Input = Reader
                typealias Output = Value
                typealias Buffer = String
                typealias Failure = Notation.Failure
                init(nulls: Coder.Nulls) {}
                func parse(_ input: inout Reader) throws(Failure) -> Value { try Value.parse(&input) }
                func serialize(_ output: borrowing Value, into buffer: inout String) throws(Failure) {
                    try Value.serialize(output, into: &buffer)
                    buffer += ";"
                }
            }
        }
    }

    extension Notation.Coded where Self: LosslessStringConvertible {
        static func parse(_ input: inout Notation.Reader) throws(Notation.Failure) -> Self {
            let word = try input.word()
            guard let value = Self(word) else { throw Notation.Failure(message: "not a \(Self.self): \(word)") }
            return value
        }
        static func serialize(_ output: borrowing Self, into buffer: inout String) throws(Notation.Failure) { buffer += (copy output).description }
    }
    extension String: Notation.Coded {}
    extension Int: Notation.Coded {}
    extension Double: Notation.Coded {}

    extension Optional: Notation.Coded where Wrapped: Notation.Coded {
        static func parse(_ input: inout Notation.Reader) throws(Notation.Failure) -> Self { input.take("-") ? nil : try Wrapped.parse(&input) }
        static func serialize(_ output: borrowing Self, into buffer: inout String) throws(Notation.Failure) {
            guard let value = copy output else {
                buffer += "-"
                return
            }
            try Wrapped.serialize(value, into: &buffer)
        }
    }

    extension Array: Notation.Coded where Element: Notation.Coded {
        static func parse(_ input: inout Notation.Reader) throws(Notation.Failure) -> Self {
            var elements: Self = []
            guard input.take("(") else { throw Notation.Failure(message: "expected (") }
            while !input.take(")") {
                elements.append(try Element.parse(&input))
                _ = input.take(";")
            }
            return elements
        }
        static func serialize(_ output: borrowing Self, into buffer: inout String) throws(Notation.Failure) {
            buffer += "("
            for element in copy output {
                try Element.serialize(element, into: &buffer)
                buffer += ";"
            }
            buffer += ")"
        }
    }
#endif
