#if Syntax || Macros
    public import SwiftSyntax

    extension AttributeListSyntax {
        public func argument(of name: String) -> String? {
            lazy.compactMap { element -> String? in
                guard case .attribute(let attribute) = element,
                    attribute.attributeName.trimmedDescription == name
                        || (attribute.attributeName.as(IdentifierTypeSyntax.self)?.name.text
                            ?? attribute.attributeName.as(MemberTypeSyntax.self)?.name.text) == name,
                    case .argumentList(let arguments) = attribute.arguments
                else { return nil }
                return arguments.first?.expression.trimmedDescription
            }.first
        }

        public func option(_ label: String, of name: String) -> String? {
            lazy.compactMap { element -> String? in
                guard case .attribute(let attribute) = element, attribute.attributeName.as(IdentifierTypeSyntax.self)?.name.text == name else { return nil }
                return attribute.option(label)
            }.first
        }
    }
#endif
