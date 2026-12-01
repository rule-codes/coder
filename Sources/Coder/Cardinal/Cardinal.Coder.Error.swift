public import Cardinal

extension Cardinal.Coder {

    public enum Error: Swift::Error, Hashable, Sendable {

        case ended

        case exceeds
    }
}
