#if Macros
    import SwiftSyntax
    import SwiftSyntaxMacros

    public enum Named: PeerMacro {
    }

    extension Named {
        public static func expansion(
            of node: AttributeSyntax,
            providingPeersOf declaration: some DeclSyntaxProtocol,
            in context: some MacroExpansionContext
        ) -> [DeclSyntax] {
            []
        }
    }
#endif
