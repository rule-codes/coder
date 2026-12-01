public import Cardinal

extension Swift::String.Coder.Prefixed {

    public enum Error: Swift::Error, Hashable, Sendable {

        case count(Cardinal.Coder.Error)

        case invalid
    }
}
