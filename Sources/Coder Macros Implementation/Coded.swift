#if Macros
    import Coder_Macro_Support
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacros

    public enum Coded: MemberMacro {
    }

    extension Coded {
        public static func expansion(
            of node: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) -> [DeclSyntax] {
            let refuse = { (node: any SyntaxProtocol, text: String) in context.diagnose(Diagnostic(node: node, message: Message(text: text))) }
            let name = declaration.as(StructDeclSyntax.self)?.name ?? declaration.as(EnumDeclSyntax.self)?.name
            guard let name, let record = Derivation.Record(declaration, named: name.trimmedDescription, attribute: node) else {
                refuse(node, "@Coded codes only a struct or an enum: remove it from this `\(declaration.introducer.text)` and write its coding by hand")
                return []
            }
            guard !node.formats.isEmpty else {
                refuse(node, "@Coded codes the formats it names: write `@Coded(<format>.self)`")
                return []
            }
            guard !record.isUninhabited else {
                refuse(node, "@Coded cannot code `\(name.text)`: an enum without cases has no value")
                return []
            }
            let refusals =
                Derivation.Refusal.options(of: node)
                + (declaration.as(StructDeclSyntax.self).map(Derivation.Refusal.members) ?? [])
                + (declaration.as(EnumDeclSyntax.self).map { Derivation.Refusal.cases(of: $0, attribute: node) } ?? [])
            for refusal in refusals { refuse(refusal.node, refusal.reason) }
            return record.functions(for: node.formats).map { "\(raw: $0)" }
        }
    }
#endif
