#if Syntax
    public import SwiftSyntax

    extension StructDeclSyntax {
        public var stored: [(name: String, type: TypeSyntax, attributes: AttributeListSyntax)] {
            memberBlock.members.flatMap { member -> [(name: String, type: TypeSyntax, attributes: AttributeListSyntax)] in
                guard let variable = member.decl.as(VariableDeclSyntax.self),
                    !variable.modifiers.contains(where: { $0.name.text == "static" })
                else { return [] }
                return variable.bindings.compactMap { binding in
                    guard binding.accessorBlock == nil,
                        let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.trimmedDescription,
                        let type = binding.typeAnnotation?.type.trimmed
                    else { return nil }
                    return (name: name, type: type, attributes: variable.attributes)
                }
            }
        }

        public func labels(for names: [String]) -> [String?] {
            let declared = memberBlock.members.lazy
                .compactMap { $0.decl.as(InitializerDeclSyntax.self)?.signature.parameterClause.parameters }
                .first { parameters in
                    parameters.count == names.count
                        && zip(parameters, names).allSatisfy { ($0.secondName ?? $0.firstName).text == $1 }
                }
            guard let declared else { return names }
            return declared.map { $0.firstName.tokenKind == .wildcard ? nil : $0.firstName.text }
        }
    }
#endif
