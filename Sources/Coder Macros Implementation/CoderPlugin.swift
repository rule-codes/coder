import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct CoderPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        AbsentMacro.self,
        NamedMacro.self,
    ]
}
