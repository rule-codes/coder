#if Syntax || Macros
    import SwiftSyntax

    extension Derivation.Record {
        enum Shape {
            case members([Member])
            case cases([(name: String, key: String, number: String?, members: [Member])])
            case raw(TypeSyntax)
        }
    }
#endif
