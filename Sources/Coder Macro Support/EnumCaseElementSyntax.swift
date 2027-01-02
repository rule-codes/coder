#if Syntax || Macros
    internal import SwiftSyntax

    extension EnumCaseElementSyntax {
        var literal: ExprSyntax? { rawValue?.value.trimmed }
    }
#endif
