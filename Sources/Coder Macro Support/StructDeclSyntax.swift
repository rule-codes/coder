#if Syntax
    public import SwiftSyntax

    extension StructDeclSyntax {
        public var stored: [(name: String, type: TypeSyntax, attributes: AttributeListSyntax)] {
            memberBlock.members.flatMap { member -> [(name: String, type: TypeSyntax, attributes: AttributeListSyntax)] in
                guard let variable = member.decl.as(VariableDeclSyntax.self),
                    !variable.modifiers.contains(where: { $0.name.text == "static" })
                else { return [] }
                var shared: TypeSyntax?
                return variable.bindings.reversed().compactMap { binding -> (name: String, type: TypeSyntax, attributes: AttributeListSyntax)? in
                    shared = binding.typeAnnotation?.type.trimmed ?? (binding.initializer == nil ? shared : nil)
                    guard binding.accessorBlock.map(Self.observes) != false,
                        let token = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier,
                        let type = shared
                    else { return nil }
                    return (name: token.bare, type: type, attributes: variable.attributes)
                }.reversed()
            }
        }

        private static func observes(_ block: AccessorBlockSyntax) -> Bool {
            guard case .accessors(let accessors) = block.accessors else { return false }
            return accessors.allSatisfy { ["willSet", "didSet"].contains($0.accessorSpecifier.text) }
        }

        public func labels(for names: [String]) -> [String?] {
            let declared = memberBlock.members.lazy
                .compactMap { $0.decl.as(InitializerDeclSyntax.self)?.signature.parameterClause.parameters }
                .first { parameters in
                    parameters.count == names.count
                        && zip(parameters, names).allSatisfy { ($0.secondName ?? $0.firstName).bare == $1 }
                }
            guard let declared else { return names }
            return declared.map { $0.firstName.tokenKind == .wildcard ? nil : $0.firstName.bare }
        }
    }
#endif
