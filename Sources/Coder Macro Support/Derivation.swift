#if Syntax || Macros
    public import SwiftSyntax

    public struct Derivation {
        public let format: String
        public let output: String
        public let construct: String
        public let parts: [Part]
        public var unmatched: String
        public var trailing: String?

        public init(format: String, output: String, construct: String? = nil, parts: [Part], unmatched: String? = nil, trailing: String? = nil) {
            self.format = format
            self.output = output
            self.construct = construct ?? output
            self.parts = parts
            self.unmatched = unmatched ?? "try \(format).skip(&input)"
            self.trailing = trailing
        }
    }

    extension Derivation {
        private var read: [Part] { parts.filter(\.isRead) }

        private var slots: String {
            parts.map { $0.isRead ? "var output\($0.index): (\($0.type))? = nil" : "var output\($0.index): \($0.type) = [:]" }.joined(separator: "\n    ")
        }

        private func resolved(_ part: Part, prefix: String = "") -> String {
            "try \(part.member).resolve(\(prefix)output\(part.index)\(part.absent.map { ", absent: \($0)" } ?? ""), at: input)"
        }

        private func construction(_ value: (Part) -> String) -> String {
            guard !parts.isEmpty || construct == output else { return construct }
            return "\(construct)(\(parts.map { ($0.label.map { "\($0): " } ?? "") + value($0) }.joined(separator: ", ")))"
        }

        private func loop(_ body: String) -> String {
            """
            var reading: \(format).Reading = try \(format).reading(&input)
            while let \(parts.isEmpty ? "_" : "key") = try \(format).key(&reading, from: &input) {
                \(body.replacing("\n", with: "\n    "))
            }
            """
        }

        public var parse: String {
            guard read.count > Self.piece else {
                let reads = read.map { "if try \($0.member).read(key, from: &input, into: &output\($0.index)) { continue }" }
                return """
                    \(slots.replacing("\n    ", with: "\n"))
                    \(loop((reads + [unmatched]).joined(separator: "\n")))
                    return \(construction { $0.isRead ? resolved($0) : "output\($0.index)" })
                    """
            }
            return """
                struct Slots {
                    \(slots)
                }
                @inline(never)
                func read(_ key: \(format).Key, from input: inout \(format).Input, into slots: inout Slots) throws(\(format).Failure) -> Swift.Bool {
                    \(read.map { "if try \($0.member).read(key, from: &input, into: &slots.output\($0.index)) { return true }" }.joined(separator: "\n    "))
                    return false
                }
                @inline(never)
                func resolve(_ slots: inout Slots, at input: borrowing \(format).Input) throws(\(format).Failure) {
                    \(read.map { "slots.output\($0.index) = \(resolved($0, prefix: "slots."))" }.joined(separator: "\n    "))
                }
                @inline(never)
                func record(_ slots: consuming Slots) -> \(output) {
                    \(construction { $0.isRead ? "slots.output\($0.index)!" : "slots.output\($0.index)" })
                }
                var slots = Slots()
                \(loop("if try read(key, from: &input, into: &slots) { continue }\n\(unmatched.replacing("&output", with: "&slots.output"))"))
                try resolve(&slots, at: input)
                return record(slots)
                """
        }

        public var serialize: String {
            let counts = read.map { "if !\($0.member).omits(\($0.value)) { count += 1 }" }
            let count =
                read.isEmpty
                ? "let count: Swift.UInt = 0"
                : "var count: Swift.UInt = 0\nif \(format).isCounted {\n    \(counts.joined(separator: "\n    "))\n}"
            let writes = read.map { "try \($0.member).write(\($0.value), &writing, into: &buffer)" } + [trailing].compactMap { $0 }
            return """
                \(count)
                \(writes.isEmpty ? "let" : "var") writing: \(format).Writing = try \(format).writing(count: .init(count), into: &buffer)
                \(writes.joined(separator: "\n"))
                try \(format).end(writing, into: &buffer)
                """
        }
    }

    extension EnumDeclSyntax {
        public var cases: [(name: String, values: [(label: String?, type: TypeSyntax)], attributes: AttributeListSyntax)] {
            memberBlock.members.compactMap { $0.decl.as(EnumCaseDeclSyntax.self) }.flatMap { declaration in
                declaration.elements.map { element in
                    let values = element.parameterClause?.parameters.map { (label: $0.firstName?.bare, type: $0.type.trimmed) } ?? []
                    return (name: element.name.bare, values: values, attributes: declaration.attributes)
                }
            }
        }
    }

    extension Derivation {
        public static func parse(cases: [(name: String, key: String, payload: Derivation)], format: String, output: String) -> String {
            let readers = cases.enumerated().map { index, one in
                """
                func case\(index)(_ input: inout \(format).Input) throws(\(format).Failure) -> \(output) {
                    \(one.payload.parse.replacing("\n", with: "\n    "))
                }
                """
            }
            let choices = cases.enumerated().map { index, one in
                """
                if \(format).matches(key, .init(\(one.key))) {
                    let value: \(output)
                    do throws(\(format).Failure) { value = try case\(index)(&input) } catch { throw \(format).failure(error, under: .init(\(one.key)), at: input) }
                    guard try \(format).key(&reading, from: &input) == nil else { throw \(format).unknown("a second case", at: input) }
                    return value
                }
                """
            }
            return """
                \(readers.joined(separator: "\n"))
                var reading: \(format).Reading = try \(format).reading(&input)
                guard let key = try \(format).key(&reading, from: &input) else { throw \(format).unknown("no case", at: input) }
                \(choices.joined(separator: "\n"))
                throw \(format).unknown("\\(key)", at: input)
                """
        }

        public static func serialize(cases: [(name: String, key: String, payload: Derivation)], format: String) -> String {
            let choices = cases.map { one in
                let bound = one.payload.parts.isEmpty ? "" : "(\(one.payload.parts.map { "let \($0.value)" }.joined(separator: ", ")))"
                return """
                    case .`\(one.name)`\(bound):
                        try \(format).write(.init(\(one.key)), &outer, into: &buffer)
                        \(one.payload.serialize.replacing("\n", with: "\n    "))
                    """
            }
            return """
                var outer: \(format).Writing = try \(format).writing(count: .init(1 as Swift.UInt), into: &buffer)
                switch copy output {
                \(choices.joined(separator: "\n"))
                }
                try \(format).end(outer, into: &buffer)
                """
        }
    }

    extension Derivation {
        public static func name(_ key: String, number: String?) -> String { number.map { "\(key), number: \($0)" } ?? key }

        public static func functions(format: String, output: String, access: String, parse: String, serialize: String) -> [String] {
            [
                """
                \(access)static func parse(_ input: inout \(format).Input) throws(\(format).Failure) -> \(output) {
                    \(parse.replacing("\n", with: "\n    "))
                }
                """,
                """
                \(access)static func serialize(_ output: borrowing \(output), into buffer: inout \(format).Buffer) throws(\(format).Failure) {
                    \(serialize.replacing("\n", with: "\n    "))
                }
                """,
            ]
        }
    }

    extension Derivation {

        public static var piece: Int { 32 }
    }

    extension Derivation: Swift.Sendable {}
    extension Derivation: Swift.Equatable {}
    extension Derivation: Swift.Hashable {}
#endif
