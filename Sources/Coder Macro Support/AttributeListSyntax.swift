#if Syntax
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
    }
#endif
