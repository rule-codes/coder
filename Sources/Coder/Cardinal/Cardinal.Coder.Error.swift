public import Cardinal

extension Cardinal.Coder {

    public enum Error: Swift::Error, Hashable {

        case ended

        case exceeds
    }
}
