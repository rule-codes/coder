#if Syntax || Macros
    public import SwiftSyntax

    extension TypeSyntax {
        public var wrapped: TypeSyntax? {
            if let optional = self.as(OptionalTypeSyntax.self) { return optional.wrappedType.trimmed }
            if let optional = self.as(ImplicitlyUnwrappedOptionalTypeSyntax.self) { return optional.wrappedType.trimmed }
            return arguments(of: "Optional", count: 1)?.first
        }

        public var element: TypeSyntax? {
            if let array = self.as(ArrayTypeSyntax.self) { return array.element.trimmed }
            return arguments(of: "Array", count: 1)?.first
        }

        public var pair: (key: TypeSyntax, value: TypeSyntax)? {
            if let dictionary = self.as(DictionaryTypeSyntax.self) { return (dictionary.key.trimmed, dictionary.value.trimmed) }
            guard let types = arguments(of: "Dictionary", count: 2), let key = types.first, let value = types.last else { return nil }
            return (key, value)
        }

        var isText: Bool { standard == "String" }

        var isLiteral: Bool {
            [
                "String", "Substring", "Character", "Bool", "Double", "Float", "Float16", "Float80",
                "Int", "Int8", "Int16", "Int32", "Int64", "Int128", "UInt", "UInt8", "UInt16", "UInt32", "UInt64", "UInt128",
            ].contains(standard)
        }

        private var standard: String {
            let name = trimmedDescription
            let qualifier = ["Swift.", "Swift::"].first(where: name.hasPrefix)
            return String(name.dropFirst(qualifier?.count ?? 0))
        }

        private func arguments(of name: String, count: Int) -> [TypeSyntax]? {
            let clause: GenericArgumentClauseSyntax? =
                if let identifier = self.as(IdentifierTypeSyntax.self), identifier.name.text == name {
                    identifier.genericArgumentClause
                } else if let member = self.as(MemberTypeSyntax.self), member.name.text == name, member.baseType.trimmedDescription == "Swift" {
                    member.genericArgumentClause
                } else {
                    nil
                }
            guard let clause else { return nil }
            let types = clause.arguments.compactMap { $0.argument.as(TypeSyntax.self)?.trimmed }
            return types.count == count ? types : nil
        }
    }
#endif
