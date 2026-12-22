#if os(macOS) || os(Linux)
    import Coder
    import Foundation
    import Testing

    @Suite struct `Coding.body Tests` {

        @Test(.timeLimit(.minutes(1)))
        func `the body of a leaf coder is never read`() async {
            await #expect(processExitsWith: .failure) {
                for trap in [SIGILL, SIGTRAP] { signal(trap) { _ in exit(EXIT_FAILURE) } }
                _ = Coder.Witness<Int, Int, Int, Never>(parse: { $0 }, serialize: { _, _ in }).body
            }
        }
    }
#endif
