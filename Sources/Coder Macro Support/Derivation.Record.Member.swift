#if Syntax || Macros
    import SwiftSyntax

    extension Derivation.Record {

        struct Member {
            let label: String?
            let value: String
            let key: String
            let number: String?
            let type: TypeSyntax
            let absent: String?
            let nulls: String
        }
    }
#endif
