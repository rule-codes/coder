import SwiftCompilerPlugin
import SwiftSyntaxMacros

#if Macros
    @main
    struct Plugin: CompilerPlugin {
        let providingMacros: [any Macro.Type] = [
            Absent.self,
            Named.self,
        ]
    }
#else
    @main
    struct Plugin: CompilerPlugin {
        let providingMacros: [any Macro.Type] = []
    }
#endif
