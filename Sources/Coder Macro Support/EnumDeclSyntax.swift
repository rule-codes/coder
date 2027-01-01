#if Syntax || Macros
    public import SwiftSyntax

    extension EnumCaseElementSyntax {
        var literal: ExprSyntax? { rawValue?.value.trimmed }
    }

    extension EnumDeclSyntax {
        public var cases: [(name: String, raw: ExprSyntax?, values: [(label: String?, type: TypeSyntax)], attributes: AttributeListSyntax)] {
            memberBlock.members.compactMap { $0.decl.as(EnumCaseDeclSyntax.self) }.flatMap { declaration in
                declaration.elements.map { element in
                    let values = element.parameterClause?.parameters.map { (label: $0.firstName?.bare, type: $0.type.trimmed) } ?? []
                    return (name: element.name.bare, raw: element.literal, values: values, attributes: declaration.attributes)
                }
            }
        }

        public var raw: TypeSyntax? {
            guard let type = inheritanceClause?.inheritedTypes.first?.type.trimmed else { return nil }
            return type.isLiteral || cases.contains { $0.raw != nil } ? type : nil
        }

        public var conditional: [TokenSyntax] {
            memberBlock.members.flatMap { member in
                member.decl.as(IfConfigDeclSyntax.self).map(Self.names) ?? []
            }
        }

        private static func names(in configuration: IfConfigDeclSyntax) -> [TokenSyntax] {
            configuration.clauses.compactMap { $0.elements?.as(MemberBlockItemListSyntax.self) }.flatMap { members in
                members.flatMap { member -> [TokenSyntax] in
                    if let nested = member.decl.as(IfConfigDeclSyntax.self) { return names(in: nested) }
                    return member.decl.as(EnumCaseDeclSyntax.self)?.elements.map(\.name) ?? []
                }
            }
        }

        func key(of name: String, raw literal: ExprSyntax?, attributes: AttributeListSyntax, in node: AttributeSyntax) -> String {
            guard raw == nil else { return literal?.trimmedDescription ?? "\"\(name)\"" }
            return attributes.argument(of: "Named") ?? Derivation.key(name, in: node)
        }
    }
#endif
