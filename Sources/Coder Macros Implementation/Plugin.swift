#if Macros
    import SwiftCompilerPlugin
    import SwiftSyntaxMacros

    @main
    struct Plugin: CompilerPlugin {
        let providingMacros: [any Macro.Type] = [
            Absent.self,
            Coded.self,
            Named.self,
        ]
    }
#else
    @main enum Plugin {}

    extension Plugin {
        static func main() {}
    }
#endif
