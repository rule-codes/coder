#if Syntax || Macros
    public import SwiftSyntax

    extension AttributeSyntax {
        public var formats: [String] {
            guard case .argumentList(let arguments) = arguments else { return [] }
            return arguments.prefix { $0.label == nil }.compactMap { argument in
                guard let member = argument.expression.as(MemberAccessExprSyntax.self), member.declName.baseName.text == "self" else { return nil }
                return member.base?.trimmedDescription
            }
        }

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
