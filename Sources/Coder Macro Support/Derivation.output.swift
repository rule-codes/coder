#if Syntax || Macros
    public import SwiftSyntax
    public import SwiftSyntaxMacros

    extension Derivation {
        public static func output(of record: StructDeclSyntax, in context: some MacroExpansionContext) -> String {
            output(of: record.name, generic: record.genericParameterClause, in: context)
        }

        public static func output(of choice: EnumDeclSyntax, in context: some MacroExpansionContext) -> String {
            output(of: choice.name, generic: choice.genericParameterClause, in: context)
        }

        private static func output(of name: TokenSyntax, generic: GenericParameterClauseSyntax?, in context: some MacroExpansionContext) -> String {
            let bare = name.trimmedDescription
            let shadowed = ["Coder", "Codec", "Input", "Output", "Buffer", "Failure", "Body"].contains(bare)
            let owners = shadowed ? context.owners.map { $0 + "." }.joined() : ""
            let parameters = generic.map { "<" + $0.parameters.map(\.name.text).joined(separator: ", ") + ">" }
            return owners + bare + (parameters ?? "")
        }
    }
#endif
