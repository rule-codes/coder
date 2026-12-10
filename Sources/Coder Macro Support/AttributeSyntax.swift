#if Syntax
    public import SwiftSyntax

    extension AttributeSyntax {
        public func option(_ label: String) -> String? {
            guard case .argumentList(let arguments) = arguments,
                let argument = arguments.first(where: { $0.label?.text == label })
            else { return nil }
            if let member = argument.expression.as(MemberAccessExprSyntax.self) {
                return member.declName.baseName.text
            }
            return argument.expression.trimmedDescription
        }
    }
#endif
