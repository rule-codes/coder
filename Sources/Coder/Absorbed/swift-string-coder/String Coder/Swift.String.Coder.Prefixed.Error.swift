public import Cardinal

extension Swift::String.Coder.Prefixed {

    public enum Error: Swift::Error, Hashable {

        case count(Cardinal.Coder.Error)

        case invalid
    }
}
