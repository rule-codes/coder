#if Syntax
    import Coder_Macro_Support
    import SwiftDiagnostics
    import SwiftParser
    import SwiftSyntax
    import SwiftSyntaxMacros
    import Testing

    @Suite struct `Macro Support Tests` {

        private final class Context: MacroExpansionContext {
            let lexicalContext: [Syntax]

            init(_ lexicalContext: [Syntax]) { self.lexicalContext = lexicalContext }

            func makeUniqueName(_ name: String) -> TokenSyntax { .identifier(name) }

            func diagnose(_ diagnostic: Diagnostic) {}

            func location(
                of node: some SyntaxProtocol,
                at position: PositionInSyntaxNode,
                filePathMode: SourceLocationFilePathMode
            ) -> AbstractSourceLocation? { nil }
        }

        private static func declaration<Node: DeclSyntaxProtocol>(_ source: String, as type: Node.Type) -> Node? {
            Parser.parse(source: source).statements.first?.item.as(type)
        }

        @Test(arguments: [
            ("name", "name"), ("userName", "user_name"), ("userID", "user_id"), ("URLPath", "url_path"), ("line2Text", "line2_text"), ("", ""),
            ("userIDs", "user_ids"), ("imageURLs", "image_urls"), ("URLsAndNames", "urls_and_names"), ("URLIsValid", "url_is_valid"),
            ("isURLAsString", "is_url_as_string"),
        ])
        func `a name in snake case has an underscore at each word`(name: String, snake: String) {
            #expect(name.snake == snake)
        }

        @Test
        func `an attribute gives its first argument, and an option by its label`() throws {
            let declaration = try #require(
                Self.declaration("@Named(\"key\") @Coded(case: .snake, depth: 3) @Plain var a: Int", as: VariableDeclSyntax.self)
            )
            #expect(declaration.attributes.argument(of: "Named") == "\"key\"")
            #expect(declaration.attributes.argument(of: "Plain") == nil)
            #expect(declaration.attributes.argument(of: "Other") == nil)
            let coded = try #require(
                declaration.attributes.compactMap { $0.as(AttributeSyntax.self) }.first { $0.attributeName.trimmedDescription == "Coded" }
            )
            #expect(coded.option("case") == "snake")
            #expect(coded.option("depth") == "3")
            #expect(coded.option("other") == nil)
        }

        @Test
        func `an attribute is found under a generic argument or a module name`() throws {
            let declaration = try #require(
                Self.declaration("@Absent<Int>(0) @Coder_Macros.Named(\"k\") var a: Int", as: VariableDeclSyntax.self)
            )
            #expect(declaration.attributes.argument(of: "Absent") == "0")
            #expect(declaration.attributes.argument(of: "Named") == "\"k\"")
            #expect(declaration.attributes.argument(of: "Coder_Macros.Named") == "\"k\"")
        }

        @Test
        func `a shared annotation and observers leave a property stored`() throws {
            let structure = try #require(
                Self.declaration(
                    "struct A { var a, b: Int; var c = 1, d: Int; var e: Int = 0 { didSet {} }; var f: Int { get { 0 } set {} } }",
                    as: StructDeclSyntax.self
                )
            )
            #expect(structure.stored.map(\.name) == ["a", "b", "d", "e"])
        }

        @Test
        func `the owners of a declaration are the types around it, the outermost first`() {
            let sources = ["func run() {}", "actor E {}", "class D {}", "enum C {}", "struct B {}", "extension A.Z {}"]
            let context = Context(sources.compactMap { Parser.parse(source: $0).statements.first.map { Syntax($0.item) } })
            #expect(context.owners == ["A.Z", "B", "C", "D", "E"])
        }

        @Test(arguments: [
            ("struct Line {}", "Line"), ("struct Output {}", "Cart.Output"), ("struct Box<Value, Label> {}", "Box<Value, Label>"),
            ("struct Body<Value> {}", "Cart.Body<Value>"),
        ])
        func `a record that a coder's own name hides is named under its owners`(source: String, output: String) throws {
            let record = try #require(Self.declaration(source, as: StructDeclSyntax.self))
            let context = Context(Parser.parse(source: "struct Cart {}").statements.map { Syntax($0.item) })
            #expect(Derivation.output(of: record, in: context) == output)
        }

        @Test
        func `the stored properties of a struct are its typed variables without accessors`() throws {
            let structure = try #require(
                Self.declaration(
                    """
                    struct A {
                        @Named("key") let `default`: Int, b: String
                        static let c: Int = 0
                        var d: Int { 0 }
                        var e = 1
                        var (f, g): (Int, Int)
                        func run() {}
                    }
                    """,
                    as: StructDeclSyntax.self
                )
            )
            #expect(structure.stored.map(\.name) == ["default", "b"])
            #expect(structure.stored.map(\.type.description) == ["Int", "String"])
            #expect(structure.stored.first?.attributes.argument(of: "Named") == "\"key\"")
        }

        @Test
        func `a constant with a value and a lazy variable are not stored`() throws {
            let structure = try #require(
                Self.declaration("struct A { let a: Int = 1; lazy var b: Int = 2; let c: Int; var d: Int = 3 }", as: StructDeclSyntax.self)
            )
            #expect(structure.stored.map(\.name) == ["c", "d"])
        }

        @Test
        func `a constant with a value and a tuple of names are named`() throws {
            let structure = try #require(
                Self.declaration(
                    "struct A { let a = 1, b: Int; let c: Int = 2; static let d = 3; var e = 4; var (f, g): (Int, Int) }",
                    as: StructDeclSyntax.self
                )
            )
            #expect(structure.constants.map(\.text) == ["a", "c"])
            #expect(structure.destructured.map(\.trimmedDescription) == ["(f, g)"])
        }

        @Test
        func `a variable without a written type, and one inside a condition, are named`() throws {
            let structure = try #require(
                Self.declaration(
                    """
                    struct A {
                        var a = 0, b: Int
                        let c = 1
                        #if X
                            var d: Int
                            #if Y
                                let e: Int = 0
                            #endif
                            var f: Int { 0 }
                        #endif
                    }
                    """,
                    as: StructDeclSyntax.self
                )
            )
            #expect(structure.unannotated.map(\.text) == ["a"])
            #expect(structure.conditional.map(\.text) == ["d", "e"])
        }

        @Test
        func `a static or lazy variable is named neither as unannotated nor as conditional`() throws {
            let structure = try #require(
                Self.declaration(
                    """
                    struct A {
                        static var a = 0
                        lazy var b = 0
                        private var c = 0
                        #if X
                            static var d: Int = 0
                            lazy var e: Int = 0
                            private var f: Int
                        #endif
                    }
                    """,
                    as: StructDeclSyntax.self
                )
            )
            #expect(structure.unannotated.map(\.text) == ["c"])
            #expect(structure.conditional.map(\.text) == ["f"])
        }

        @Test
        func `the cases of an enum give their names, raw values, values and annotations`() throws {
            let choice = try #require(
                Self.declaration("enum A { @Named(\"k\") case `default`, b(Int, at: String); case c(_ d: Int) }", as: EnumDeclSyntax.self)
            )
            #expect(choice.cases.map(\.name) == ["default", "b", "c"])
            #expect(choice.cases.map { $0.values.map(\.label) } == [[], [nil, "at"], ["_"]])
            #expect(choice.cases.map { $0.attributes.argument(of: "Named") } == ["\"k\"", "\"k\"", nil])
            #expect(choice.raw == nil)
        }

        @Test(
            arguments: [
                ("enum A: String { case a }", "String"), ("enum A: Swift.Int8, B { case a }", "Swift.Int8"), ("enum A: Token { case a = \"x\" }", "Token"),
                ("enum A: Token { case a }", nil), ("enum A { case a }", nil),
            ] as [(String, String?)]
        )
        func `the raw type of an enum is a literal's type, or the first type when a case writes its value`(source: String, raw: String?) throws {
            let choice = try #require(Self.declaration(source, as: EnumDeclSyntax.self))
            #expect(choice.raw?.trimmedDescription == raw)
        }

        @Test
        func `a case inside a condition is named`() throws {
            let choice = try #require(
                Self.declaration("enum A {\ncase a\n#if X\ncase b, c\n#if Y\ncase d\n#endif\nvar e: Int { 0 }\n#endif\n}", as: EnumDeclSyntax.self)
            )
            #expect(choice.conditional.map(\.text) == ["b", "c", "d"])
        }

        @Test
        func `an enum that a coder's own name hides is named under its owners`() throws {
            let choice = try #require(Self.declaration("enum Output<Value> { case a(Value) }", as: EnumDeclSyntax.self))
            let context = Context(Parser.parse(source: "struct Cart {}").statements.map { Syntax($0.item) })
            #expect(Derivation.output(of: choice, in: context) == "Cart.Output<Value>")
        }

        private static func type(_ source: String) -> TypeSyntax? {
            declaration("var a: \(source)", as: VariableDeclSyntax.self)?.bindings.first?.typeAnnotation?.type
        }

        @Test(arguments: ["Int?", "Int!", "Optional<Int>", "Swift.Optional<Int>"])
        func `every spelling of an optional gives what it wraps`(source: String) {
            let type = Self.type(source)

            #expect(type?.wrapped?.trimmedDescription == "Int")
            #expect(type?.element == nil)
        }

        @Test(arguments: ["[Int]", "Array<Int>", "Swift.Array<Int>"])
        func `every spelling of an array gives its element`(source: String) {
            #expect(Self.type(source)?.element?.trimmedDescription == "Int")
        }

        @Test(arguments: ["[String: Int]", "Dictionary<String, Int>", "Swift.Dictionary<String, Int>"])
        func `every spelling of a dictionary gives its key and value`(source: String) {
            let pair = Self.type(source)?.pair

            #expect(pair?.key.trimmedDescription == "String")
            #expect(pair?.value.trimmedDescription == "Int")
        }

        @Test
        func `a type that is written otherwise is no optional, array or dictionary`() {
            for source in ["(Int, Int)", "Int", "Optional", "Dictionary<Int>"] {
                let type = Self.type(source)

                #expect(type != nil)
                #expect(type?.wrapped == nil)
                #expect(type?.element == nil)
                #expect(type?.pair == nil)
            }
        }

        @Test
        func `an empty condition holds no property`() throws {
            let structure = try #require(Self.declaration("struct A {\n#if DEBUG\n#endif\n}", as: StructDeclSyntax.self))
            #expect(structure.conditional.isEmpty)
        }

        @Test
        func `the labels of a struct are those of the initializer that takes its names`() throws {
            let structure = try #require(
                Self.declaration("struct A { init(b: Int) {}; init(_: Int, _: Int) {}; init(p: Int, q: Int) {}; init(_ a: Int, with b: Int) {} }", as: StructDeclSyntax.self)
            )
            #expect(structure.labels(for: ["a", "b"]) == [nil, "with"])
            #expect(structure.labels(for: ["p", "q"]) == ["p", "q"])
            #expect(structure.labels(for: ["c", "d"]) == ["c", "d"])
        }
    }
#endif
