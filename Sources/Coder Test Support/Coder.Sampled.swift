public import Coder

extension Coder {

    public enum Sampled: Swift::String, Hashable, Sendable {
        case first
        case second = "the second"
    }
}
