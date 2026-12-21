#if Syntax
    import SwiftSyntax

    extension TokenSyntax {
        var bare: String {
            identifier?.name ?? trimmedDescription
        }
    }
#endif
