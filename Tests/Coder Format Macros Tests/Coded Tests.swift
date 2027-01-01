#if Macros
    import Coder
    import Coder_Format_Macros
    import Coder_Macros
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacroExpansion
    import SwiftSyntaxMacros
    import Testing

    @testable import Coder_Macros_Implementation

    @Coded(Notation.Format.self)
    private struct Address: Notation.Coded, Equatable {
        var street: String
        @Named("no") var number: Int
        @Absent(1.5) var weight: Double
    }

    @Coded(Notation.Format.self)
    private enum Figure: Notation.Coded, Equatable {
        case circle(radius: Double)
        case label(String, at: Address)
        case nothing
    }

    private struct Sealed: Notation.Coded, Equatable {
        static func parse(_ input: inout Notation.Reader) throws(Notation.Failure) -> Self { Self() }
        static func serialize(_ output: borrowing Self, into buffer: inout String) throws(Notation.Failure) {
            throw Notation.Failure(message: "sealed")
        }
    }

    @Coded(Notation.Format.self)
    private struct Letter: Notation.Coded, Equatable {
        var seal: Sealed
    }

    @Coded(Notation.Format.self)
    private struct Parcel: Notation.Coded, Equatable {
        var letter: Letter
    }

    @Coded(Notation.Format.self, keys: .snake)
    private struct Wide: Notation.Coded, Equatable {
        var a0, a1, a2, a3, a4, a5, a6, a7, a8, a9: Int
        var b0, b1, b2, b3, b4, b5, b6, b7, b8, b9: Int
        var c0, c1, c2, c3, c4, c5, c6, c7, c8, c9: Int
        var firstName, lastName, middleName: String
    }

    private enum Terse: Coder.Format {
        typealias Input = Notation.Reader
        typealias Buffer = String
        typealias Key = String
        typealias Failure = Notation.Failure

        static func reading(_ input: inout Notation.Reader) throws(Failure) {}
        static func key(_ reading: inout Void, from input: inout Notation.Reader) throws(Failure) -> String? { nil }
        static func matches(_ key: borrowing String, _ name: borrowing Coder.Name) -> Bool { copy key == name.text }
        static func skip(_ input: inout Notation.Reader) throws(Failure) {}
        static func unknown(_ name: String, at input: borrowing Notation.Reader) -> Failure { Failure(message: name) }
        static func missing(_ name: borrowing Coder.Name, at input: borrowing Notation.Reader) -> Failure { Failure(message: name.text) }
        static func failure(_ failure: Failure, under name: borrowing Coder.Name, at input: borrowing Notation.Reader) -> Failure {
            failure
        }
        static var isCounted: Bool { false }
        static func writing(count: Cardinal, into buffer: inout String) throws(Failure) {}
        static func write(_ name: borrowing Coder.Name, _ writing: inout Void, into buffer: inout String) throws(Failure) {}
        static func end(_ writing: consuming Void, into buffer: inout String) throws(Failure) {}
    }

    @Suite struct `Coded Tests` {

        @Test func `a format that names no path passes a failure on as it is`() {
            let failure = Notation.Failure(message: "sealed")

            #expect(Terse.failure(failure, under: .init("seal")) == failure)
        }

        private func text<T: Notation.Coded>(_ value: T) throws -> String {
            var buffer = ""
            try T.serialize(value, into: &buffer)
            return buffer
        }

        private func read<T: Notation.Coded>(_ text: String, as type: T.Type = T.self) throws -> T {
            var reader = Notation.Reader(text)
            return try T.parse(&reader)
        }

        private func diagnostics(of declaration: DeclSyntax, by node: AttributeSyntax = "@Coded(Notation.Format.self)") throws -> [String] {
            let context = BasicMacroExpansionContext()
            let group = try #require(declaration.asProtocol((any DeclGroupSyntax).self))
            _ = Coder_Macros_Implementation::Coded.expansion(of: node, providingMembersOf: group, conformingTo: [], in: context)
            return context.diagnostics.map(\.message)
        }

        @Test func `a format written outside the package codes a struct and an enum`() throws {
            let address = Address(street: "Kade", number: 7, weight: 2)
            let figures: [(Figure, String)] = [
                (.circle(radius: 2.5), "(circle=(radius=2.5;))"),
                (.label("x", at: address), "(label=(_0=x;at=(street=Kade;no=7;weight=2.0;);))"),
                (.nothing, "(nothing=())"),
            ]
            for (figure, written) in figures {
                #expect(try text(figure) == written)
                #expect(try read(written) == figure)
            }
        }

        @Test func `an absent member takes its value, an unknown one is passed over, a missing one is refused`() throws {
            #expect(try read("(no=7;other=(a=1;);street=Kade;)") == Address(street: "Kade", number: 7, weight: 1.5))
            #expect(throws: Notation.Failure(message: "missing no")) { try read("(street=Kade;)", as: Address.self) }
            #expect(throws: Notation.Failure(message: "no: not a Int: x")) { try read("(no=x;)", as: Address.self) }
            #expect(throws: Notation.Failure(message: "unknown square")) { try read("(square=())", as: Figure.self) }
            #expect(throws: Notation.Failure(message: "unknown a second case")) { try read("(nothing=();nothing=())", as: Figure.self) }
        }

        @Test func `a format that says nothing of a member read twice keeps the last value`() throws {
            #expect(try read("(street=Kade;no=1;no=2;)") == Address(street: "Kade", number: 2, weight: 1.5))
        }

        @Test func `a member leaves out only what its coder leaves out`() {
            let member = Coder.Member<Notation.Format, Notation.Format.Codec<Int>>(.init("no"), .init(nulls: .written))

            #expect(!member.omits(0))
        }

        @Test func `a member that cannot be written is named by its path`() {
            #expect(throws: Notation.Failure(message: "letter: seal: sealed")) { try text(Parcel(letter: Letter(seal: Sealed()))) }
        }

        @Test func `a record of more than thirty-two members is read and written`() throws {
            let wide = Wide(
                a0: 0,
                a1: 1,
                a2: 2,
                a3: 3,
                a4: 4,
                a5: 5,
                a6: 6,
                a7: 7,
                a8: 8,
                a9: 9,
                b0: 10,
                b1: 11,
                b2: 12,
                b3: 13,
                b4: 14,
                b5: 15,
                b6: 16,
                b7: 17,
                b8: 18,
                b9: 19,
                c0: 20,
                c1: 21,
                c2: 22,
                c3: 23,
                c4: 24,
                c5: 25,
                c6: 26,
                c7: 27,
                c8: 28,
                c9: 29,
                firstName: "a",
                lastName: "b",
                middleName: "c"
            )
            let written = try text(wide)
            #expect(written.hasSuffix("c9=29;first_name=a;last_name=b;middle_name=c;)"))
            #expect(try read(written) == wide)
        }

        @Test func `what cannot be coded is refused with a reason`() throws {
            #expect(try diagnostics(of: "class C {}") == ["@Coded codes only a struct or an enum: remove it from this `class` and write its coding by hand"])
            #expect(try diagnostics(of: "struct S {}", by: "@Coded()") == ["@Coded codes the formats it names: write `@Coded(<format>.self)`"])
            #expect(try diagnostics(of: "enum E {}") == ["@Coded cannot code `E`: an enum without cases has no value"])
            #expect(
                try diagnostics(of: "struct S { var a = 1 }", by: "@Coded(X.self, keys: .kebab)") == [
                    "@Coded reads `keys:` only as `.declared` or `.snake`, not `kebab`",
                    "@Coded cannot code `a` without a written type: write `var a: <its type>`",
                ]
            )
        }
    }
#endif
