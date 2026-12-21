#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Coder_Macro_Support
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxMacros
    import Testing

    extension Allocations {
        final class Context: MacroExpansionContext {
            let lexicalContext: [Syntax] = [
                Syntax(
                    StructDeclSyntax(name: .identifier("Coded"), memberBlock: MemberBlockSyntax(members: []))
                )
            ]

            func makeUniqueName(_ name: String) -> TokenSyntax {
                .identifier(name)
            }

            func diagnose(_ diagnostic: Diagnostic) {}

            func location(
                of node: some SyntaxProtocol,
                at position: PositionInSyntaxNode,
                filePathMode: SourceLocationFilePathMode
            ) -> AbstractSourceLocation? {
                nil
            }
        }

        @Test
        func `AttributeSyntax.option(_:) makes at most one allocation`() {
            let attribute = AttributeSyntax(
                attributeName: IdentifierTypeSyntax(name: .identifier("Coded")),
                leftParen: .leftParenToken(),
                arguments: .argumentList(
                    LabeledExprListSyntax([
                        LabeledExprSyntax(
                            label: .identifier("case"),
                            colon: .colonToken(),
                            expression: MemberAccessExprSyntax(name: .identifier("snake"))
                        )
                    ])
                ),
                rightParen: .rightParenToken()
            )
            Self.record("AttributeSyntax.option(_:)", expected: 1) {
                Benchmark.consume(attribute.option("case"))
            }
        }

        @Test
        func `MacroExpansionContext.owners makes at most one allocation`() {
            let context = Context()
            Self.record("MacroExpansionContext.owners", expected: 1) {
                Benchmark.consume(context.owners)
            }
        }
    }
#endif
