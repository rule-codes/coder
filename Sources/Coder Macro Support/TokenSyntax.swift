#if Syntax
    import SwiftSyntax

    extension TokenSyntax {
        /// The name without the backticks that let a keyword be a name, such as `operator` for `` `operator` ``: a key, a
        /// label and a member after a dot need none.
        var bare: String {
            identifier?.name ?? trimmedDescription
        }
    }
#endif
