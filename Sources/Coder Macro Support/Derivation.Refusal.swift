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

    extension Derivation.Refusal {
        public static func cases(of choice: EnumDeclSyntax, attribute node: AttributeSyntax) -> [Self] {
            let declarations = choice.memberBlock.members.compactMap { $0.decl.as(EnumCaseDeclSyntax.self) }
            return choice.conditional.map {
                Self($0, "@Coded cannot code `\($0.text)` inside `#if`: declare it outside the condition")
            }
                + declarations.flatMap { refusals(of: $0, isRaw: choice.raw != nil) }
                + repeated(in: choice, attribute: node).map {
                    Self(node, "@Coded cannot tell two cases named \($0) apart: give each its own name with `@Named`")
                }
        }

        private static func refusals(of declaration: EnumCaseDeclSyntax, isRaw: Bool) -> [Self] {
            var refusals = ["Absent", "Rest"].filter(declaration.attributes.contains).map {
                Self(declaration, "@Coded reads `@\($0)` only on a property of a struct: remove it from this case")
            }
            guard declaration.attributes.contains("Named") else { return refusals }
            if isRaw {
                refusals.append(Self(declaration, "@Coded codes a case with a raw value as that value: write the name there, without `@Named`"))
            } else if declaration.elements.count > 1 {
                refusals.append(Self(declaration, "@Named names one case: declare each case on its own"))
            }
            return refusals
        }

        private static func repeated(in choice: EnumDeclSyntax, attribute node: AttributeSyntax) -> [String] {
            var taken: Set<String> = []
            return choice.cases.map { choice.key(of: $0.name, raw: $0.raw, attributes: $0.attributes, in: node) }.filter { !taken.insert($0).inserted }
        }
    }

    extension Derivation.Refusal: Swift.Sendable {}
#endif
