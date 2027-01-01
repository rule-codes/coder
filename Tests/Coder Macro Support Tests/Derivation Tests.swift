#if Syntax
    import Coder_Macro_Support
    import SwiftParser
    import SwiftSyntax
    import Testing

    @Suite struct `Derivation Tests` {

        private static func record(_ source: String, named name: String = "A", owned: [String] = []) throws -> Derivation.Record? {
            let item = try #require(Parser.parse(source: source).statements.first?.item.as(DeclSyntax.self))
            let group = try #require(item.asProtocol((any DeclGroupSyntax).self))
            let node = try #require(group.attributes.first?.as(AttributeSyntax.self))
            return Derivation.Record(group, named: name, attribute: node, owned: owned)
        }

        private static func text(_ source: String) throws -> (parse: String, serialize: String) {
            try #require(try record(source)).text(in: "F")
        }

        @Test
        func `a struct is coded by its stored properties, with their names, defaults and numbers`() throws {
            let text = try Self.text(
                """
                @Coded(F.self, keys: .snake, nulls: .omitted) struct A {
                    var userName: String
                    @Named("renamed", number: 2) @Absent(7) var count: Int
                    var note: String?
                }
                """
            )

            #expect(text.parse.contains(#"F.Part(.init("user_name"), F.Codec<String>(nulls: .omitted))"#))
            #expect(text.parse.contains(#"F.Part(.init("renamed", number: 2), F.Codec<Int>(nulls: .omitted))"#))
            #expect(text.parse.contains("resolve(output1, absent: 7, at: input)"))
            #expect(text.parse.contains("resolve(output2, absent: .some(nil), at: input)"))
            #expect(text.parse.contains("return A(userName: try "))
            #expect(text.serialize.contains(".omits(output.`userName`)"))
        }

        @Test
        func `a coder of the caller's own takes the place of the format's`() throws {
            let record = try #require(try Self.record("@Coded(F.self) struct A { var a: Int }"))
            let text = record.text(in: "F") { type, nulls in "own(\(type.trimmedDescription), \(nulls))" }

            #expect(text.parse.contains(#"F.Part(.init("a"), own(Int, .written))"#))
        }

        @Test
        func `each format gets a function that reads and one that writes, as open as the type`() throws {
            let record = try #require(try Self.record("@Coded(F.self, G.self) public struct A { var a: Int }"))
            let functions = record.functions(for: ["F", "G"])

            #expect(functions.count == 4)
            #expect(functions.first?.hasPrefix("public static func parse(_ input: inout F.Input) throws(F.Failure) -> A {") == true)
            #expect(functions.last?.hasPrefix("public static func serialize(_ output: borrowing A, into buffer: inout G.Buffer)") == true)
        }

        @Test
        func `an enum is coded as the name of its case, alone or as the key of its values`() throws {
            let text = try Self.text(
                """
                @Coded(F.self) enum A {
                    @Named("o", number: 3) case one(Int, label: String)
                    case nothing
                }
                """
            )

            #expect(text.parse.contains(#"if F.matches(key, .init("o", number: 3)) {"#))
            #expect(text.parse.contains(#"if F.matches(name, .init("nothing")) {"#))
            #expect(text.parse.contains(#"F.Part(.init("_0"), F.Codec<Int>(nulls: .written))"#))
            #expect(text.parse.contains("return A.`one`(try "))
            #expect(text.parse.contains("return A.`nothing`"))
            #expect(text.serialize.contains("case .`one`(let value0, let value1):"))
            #expect(text.serialize.contains("case .`nothing`:"))
        }

        @Test
        func `a struct without properties writes a count of nothing`() throws {
            let text = try Self.text("@Coded(F.self) struct A {}")

            #expect(text.parse.contains("return A()"))
            #expect(text.serialize.hasPrefix("let count: Swift.UInt = 0"))
        }

        @Test
        func `a struct with more properties than one function holds keeps them in slots`() throws {
            let count = Derivation.piece + 1
            let properties = (0..<count).map { "var a\($0): Int" }.joined(separator: "\n")
            let text = try Self.text("@Coded(F.self) struct A {\n\(properties)\n}")

            #expect(text.parse.hasPrefix("struct Slots {"))
            #expect(text.parse.contains("slots.output\(count - 1) = try "))
            #expect(text.parse.contains("a\(count - 1): slots.output\(count - 1)!"))
        }

        @Test
        func `a part that is not read is collected beside the others and written after them`() {
            let derivation = Derivation(
                format: "F",
                output: "A",
                parts: [
                    .init(index: 0, label: "rest", type: "[String: Int]", member: "rest", absent: nil, value: "output.rest", isRead: false)
                ],
                trailing: "try writeRest(output.rest)"
            )

            #expect(derivation.parse.contains("var output0: [String: Int] = [:]"))
            #expect(derivation.parse.contains("return A(rest: output0)"))
            #expect(derivation.serialize.contains("try writeRest(output.rest)"))
        }

        @Test
        func `a struct says which of the attributes it was asked about stands on a property`() throws {
            let source = "@Coded(F.self) struct A { @Named(\"k\") var a: Int }"

            #expect(try Self.record(source, owned: ["Other", "Named"])?.foreign == "Named")
            #expect(try Self.record(source, owned: ["Other"])?.foreign == nil)
            #expect(try Self.record("@Coded(F.self) enum A { case a }", owned: ["Named"])?.foreign == nil)
        }

        @Test
        func `only an enum without cases has no value, and only a struct or an enum is a record`() throws {
            #expect(try Self.record("@Coded(F.self) enum A {}")?.isUninhabited == true)
            #expect(try Self.record("@Coded(F.self) enum A { case a }")?.isUninhabited == false)
            #expect(try Self.record("@Coded(F.self) struct A {}")?.isUninhabited == false)
            #expect(try Self.record("@Coded(F.self) class A {}") == nil)
        }

        @Test
        func `each property that cannot be coded is refused by its name`() throws {
            let item = try #require(
                Parser.parse(
                    source: """
                        struct A {
                            var untyped = 0
                            let fixed = 1
                            var (first, second): (Int, Int)
                            #if X
                                var hidden: Int
                            #endif
                        }
                        """
                ).statements.first?.item.as(StructDeclSyntax.self)
            )
            let reasons = Derivation.Refusal.members(of: item).map(\.reason)

            #expect(reasons.count == 4)
            #expect(zip(reasons, ["untyped", "fixed", "(first, second)", "hidden"]).allSatisfy { $0.contains("`\($1)`") })
        }

        @Test
        func `an option that is not one of its two values is refused`() throws {
            let item = try #require(
                Parser.parse(source: "@Coded(F.self, keys: .camel, nulls: .dropped) struct A {}")
                    .statements.first?.item.as(StructDeclSyntax.self)
            )
            let node = try #require(item.attributes.first?.as(AttributeSyntax.self))

            #expect(Derivation.Refusal.options(of: node).count == 2)
        }
    }
#endif
