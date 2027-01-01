extension Coder {

    public protocol Textual {
        init(coded text: Swift::String) throws(Coder.Refusal)

        var coded: Swift::String { get }
    }
}
