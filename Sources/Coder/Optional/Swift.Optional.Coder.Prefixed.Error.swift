extension Swift::Optional.Coder.Prefixed {
    public enum Error: Swift::Error {

        case ended

        case unknown(UInt8)

        case wrapped(Wrapped.Failure)
    }
}
