#if Syntax || Macros
    public import SwiftSyntax

    extension Derivation {
        public struct Record {
            public let name: String
            public let access: String
            let shape: Shape
            let owned: [String]

            enum Shape {
                case members([Member])
                case cases([(name: String, key: String, number: String?, members: [Member])])
            }

            struct Member {
                let label: String?
                let value: String
                let key: String
                let number: String?
                let type: TypeSyntax
                let absent: String?
                let nulls: String
            }
        }
    }

    extension Derivation.Record {
        public init?(_ declaration: some DeclGroupSyntax, named name: String, attribute node: AttributeSyntax, owned: [String] = []) {
            let key = { (name: String) in "\"\(node.option("keys") == "snake" ? name.snake : name)\"" }
            let nulls = node.option("nulls") == "omitted" ? ".omitted" : ".written"
            self.name = name
            self.access = declaration.modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
            if let record = declaration.as(StructDeclSyntax.self) {
                let stored = record.stored
                self.owned = owned.filter { attribute in stored.contains { $0.attributes.contains(attribute) } }
                self.shape = .members(
                    zip(stored, record.labels(for: stored.map(\.name))).map { member, label in
                        Member(
                            label: label,
                            value: "output.`\(member.name)`",
                            key: member.attributes.argument(of: "Named") ?? key(member.name),
                            number: member.attributes.option("number", of: "Named"),
                            type: member.type,
                            absent: member.attributes.argument(of: "Absent"),
                            nulls: nulls
                        )
                    }
                )
            } else if let choice = declaration.as(EnumDeclSyntax.self) {
                self.owned = []
                self.shape = .cases(
                    choice.cases.map { one in
                        let members = one.values.enumerated().map { index, value in
                            let label = value.label.flatMap { $0 == "_" ? nil : $0 }
                            return Member(
                                label: label,
                                value: "value\(index)",
                                key: key(label ?? "_\(index)"),
                                number: nil,
                                type: value.type,
                                absent: nil,
                                nulls: nulls
                            )
                        }
                        return (one.name, one.attributes.argument(of: "Named") ?? key(one.name), one.attributes.option("number", of: "Named"), members)
                    }
                )
            } else {
                return nil
            }
        }
    }

    extension Derivation.Record {
        public func text(in format: String, coder: ((TypeSyntax, String) -> String)? = nil) -> (parse: String, serialize: String) {
            let coder = coder ?? { type, nulls in "\(format).Codec<\(type.trimmedDescription)>(nulls: \(nulls))" }
            let derivation = { (members: [Member], construct: String?) in
                Derivation(
                    format: format,
                    output: name,
                    construct: construct,
                    parts: members.enumerated().map { index, member in
                        .init(
                            index: index,
                            label: member.label,
                            type: member.type.trimmedDescription,
                            member: "\(format).Part(.init(\(Derivation.name(member.key, number: member.number))), \(coder(member.type, member.nulls)))",
                            absent: member.absent ?? (member.type.wrapped == nil ? nil : ".some(nil)"),
                            value: member.value
                        )
                    }
                )
            }
            switch shape {
            case .members(let members):
                let derivation = derivation(members, nil)
                return (derivation.parse, derivation.serialize)

            case .cases(let cases):
                let cases = cases.map { one in
                    (name: one.name, key: Derivation.name(one.key, number: one.number), payload: derivation(one.members, "\(name).`\(one.name)`"))
                }
                return (Derivation.parse(cases: cases, format: format, output: name), Derivation.serialize(cases: cases, format: format))
            }
        }

        public func functions(for formats: [String]) -> [String] {
            formats.flatMap { format in
                let text = text(in: format)
                return Derivation.functions(format: format, output: name, access: access, parse: text.parse, serialize: text.serialize)
            }
        }

        public var foreign: String? { owned.first }

        public var isUninhabited: Bool {
            guard case .cases(let cases) = shape else { return false }
            return cases.isEmpty
        }
    }

    extension AttributeListSyntax {
        func contains(_ name: String) -> Bool {
            contains { element in
                guard case .attribute(let attribute) = element else { return false }
                return attribute.attributeName.as(IdentifierTypeSyntax.self)?.name.text == name
            }
        }
    }

    extension Derivation.Record: Swift.Sendable {}
#endif
