#if Syntax || Macros
    public import SwiftSyntax
    public import SwiftSyntaxMacros

    extension Derivation {
        public static func output(of record: StructDeclSyntax, in context: some MacroExpansionContext) -> String {
            let bare = record.name.trimmedDescription
            let shadowed = ["Coder", "Codec", "Input", "Output", "Buffer", "Failure", "Body"].contains(bare)
            let owners = shadowed ? context.owners.map { $0 + "." }.joined() : ""
            let parameters = record.genericParameterClause.map { "<" + $0.parameters.map(\.name.text).joined(separator: ", ") + ">" }
            return owners + bare + (parameters ?? "")
        }
    }
#endif
