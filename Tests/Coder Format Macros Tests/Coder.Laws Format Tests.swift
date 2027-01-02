#if Macros
    import Coder
    import Coder_Test_Support
    import Testing

    @Suite struct `Coder.Laws Format Tests` {
        @Test func `a format reads back the name it writes`() {
            #expect(Coder::Coder.Laws.names(Notation.Format.self, Coder.Name("port"), reading: Notation.Reader.init))
        }
    }
#endif
