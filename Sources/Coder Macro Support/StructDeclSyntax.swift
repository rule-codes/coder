#if Syntax || Macros
    public import SwiftSyntax

    extension StructDeclSyntax {
        public var stored: [(name: String, type: TypeSyntax, attributes: AttributeListSyntax)] {
            memberBlock.members.flatMap { member -> [(name: String, type: TypeSyntax, attributes: AttributeListSyntax)] in
                guard let variable = member.decl.as(VariableDeclSyntax.self),
                    !variable.modifiers.contains(where: { ["static", "lazy"].contains($0.name.text) })
                else { return [] }
                let constant = variable.bindingSpecifier.text == "let"
                var shared: TypeSyntax?
                return variable.bindings.reversed().compactMap { binding -> (name: String, type: TypeSyntax, attributes: AttributeListSyntax)? in
                    shared = binding.typeAnnotation?.type.trimmed ?? (binding.initializer == nil ? shared : nil)
                    guard !(constant && binding.initializer != nil),
                        binding.accessorBlock.map(Self.observes) != false,
                        let token = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier,
                        let type = shared
                    else { return nil }
                    return (name: token.bare, type: type, attributes: variable.attributes)
                }.reversed()
            }
        }

        public var unannotated: [TokenSyntax] {
            memberBlock.members.flatMap { member -> [TokenSyntax] in
                guard let variable = member.decl.as(VariableDeclSyntax.self),
                    variable.bindingSpecifier.text == "var",
                    !variable.modifiers.contains(where: { ["static", "lazy"].contains($0.name.text) })
                else { return [] }
                return variable.bindings.compactMap { binding in
                    guard binding.typeAnnotation == nil, binding.initializer != nil else { return nil }
                    return binding.pattern.as(IdentifierPatternSyntax.self)?.identifier
                }
            }
        }

        public var constants: [TokenSyntax] {
            memberBlock.members.flatMap { member -> [TokenSyntax] in
                guard let variable = member.decl.as(VariableDeclSyntax.self),
                    variable.bindingSpecifier.text == "let",
                    !variable.modifiers.contains(where: { ["static", "lazy"].contains($0.name.text) })
                else { return [] }
                return variable.bindings.compactMap { binding in
                    guard binding.initializer != nil else { return nil }
                    return binding.pattern.as(IdentifierPatternSyntax.self)?.identifier
                }
            }
        }

        public var destructured: [PatternSyntax] {
            memberBlock.members.flatMap { member -> [PatternSyntax] in
                guard let variable = member.decl.as(VariableDeclSyntax.self),
                    !variable.modifiers.contains(where: { ["static", "lazy"].contains($0.name.text) })
                else { return [] }
                return variable.bindings.compactMap { binding in
                    binding.pattern.is(TuplePatternSyntax.self) ? binding.pattern : nil
                }
            }
        }

        public var conditional: [TokenSyntax] {
            memberBlock.members.flatMap { member in
                member.decl.as(IfConfigDeclSyntax.self).map(Self.properties) ?? []
            }
        }

        private static func properties(in configuration: IfConfigDeclSyntax) -> [TokenSyntax] {
            configuration.clauses.compactMap { $0.elements?.as(MemberBlockItemListSyntax.self) }.flatMap { members in
                members.flatMap { member -> [TokenSyntax] in
                    if let nested = member.decl.as(IfConfigDeclSyntax.self) { return properties(in: nested) }
                    guard let variable = member.decl.as(VariableDeclSyntax.self),
                        !variable.modifiers.contains(where: { ["static", "lazy"].contains($0.name.text) })
                    else { return [] }
                    return variable.bindings.compactMap { binding in
                        guard binding.accessorBlock.map(observes) != false else { return nil }
                        return binding.pattern.as(IdentifierPatternSyntax.self)?.identifier
                    }
                }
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
