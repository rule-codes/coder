#if os(macOS) && Map && Skip
    import Diagnostic_Test_Support
    import Foundation
    import Testing

    @Suite
    private struct `Compiler Tests` {
        @Test
        func `a coder made with a one-way map does not conform to Coding`() throws {
            let run = try typecheck("One Way Map.swift")

            #expect(run.rejected, "Fixture unexpectedly typechecked")
            #expect(run.output.contains("conform to 'Coding'"), "\(run.output)")
        }

        @Test
        func `a value that Skip discards must be Void`() throws {
            let run = try typecheck("Discarded Value.swift")

            #expect(run.rejected, "Fixture unexpectedly typechecked")
            #expect(run.output.contains("requires the types 'String' and '()' be equivalent"), "\(run.output)")
        }

        private func typecheck(_ name: String) throws -> Compiler.Run {
            let products = try Compiler.Products(holding: "Coder", above: Bundle.module)
            let fixture = try #require(Bundle.module.resourceURL)
                .appendingPathComponent("Fixtures")
                .appendingPathComponent(name)
            let run = try Compiler.run(
                [
                    "-typecheck", "-swift-version", "6",
                    "-enable-experimental-feature", "Lifetimes",
                    "-module-name", "Proof",
                ] + products.search + [fixture.path]
            )
            #expect(run.resolved, "\(run.output)")
            return run
        }
    }
#endif
