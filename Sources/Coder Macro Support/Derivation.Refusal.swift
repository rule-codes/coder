#if Syntax || Macros
    public import SwiftSyntax

    extension Derivation {
        public struct Refusal {
            public let node: Syntax
            public let reason: String

            init(_ node: some SyntaxProtocol, _ reason: String) {
                self.node = Syntax(node)
                self.reason = reason
            }
        }
    }

    extension Derivation.Refusal {
        public static func options(of attribute: AttributeSyntax) -> [Self] {
            [("keys", "declared", "snake"), ("nulls", "written", "omitted")].compactMap { label, usual, other in
                guard let given = attribute.option(label), given != usual, given != other else { return nil }
                return Self(attribute, "@Coded reads `\(label):` only as `.\(usual)` or `.\(other)`, not `\(given)`")
            }
        }

        public static func members(of record: StructDeclSyntax) -> [Self] {
            record.unannotated.map {
                Self($0, "@Coded cannot code `\($0.text)` without a written type: write `var \($0.text): <its type>`")
            }
                + record.constants.map {
                    Self(
                        $0,
                        "@Coded never writes or reads `\($0.text)`, a `let` with a value: "
                            + "write `var \($0.text): <its type>` to code it, or `static let \($0.text)` if it is no part of the value"
                    )
                }
                + record.destructured.map {
                    Self($0, "@Coded cannot code `\($0.trimmedDescription)`: declare each name on its own, with its type")
                }
                + record.conditional.map {
                    Self($0, "@Coded cannot code `\($0.text)` inside `#if`: declare it outside the condition")
                }
        }
    }

    extension Derivation.Refusal: Swift.Sendable {}
#endif
