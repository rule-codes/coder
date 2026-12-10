#if Syntax
    import SwiftSyntax
    public import SwiftSyntaxMacros

    extension MacroExpansionContext {
        public var owners: [String] {
            lexicalContext.reversed().compactMap { node -> String? in
                if let owner = node.as(StructDeclSyntax.self) { return owner.name.trimmedDescription }
                if let owner = node.as(EnumDeclSyntax.self) { return owner.name.trimmedDescription }
                if let owner = node.as(ClassDeclSyntax.self) { return owner.name.trimmedDescription }
                if let owner = node.as(ActorDeclSyntax.self) { return owner.name.trimmedDescription }
                if let owner = node.as(ExtensionDeclSyntax.self) { return owner.extendedType.trimmedDescription }
                return nil
            }
        }
    }
#endif
