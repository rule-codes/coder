public import Coder

extension Coder {

    public struct Samples<each Value> {
        public let types: (repeat Coder.Sample<each Value>)

        public init(_ types: repeat Coder.Sample<each Value>) { self.types = (repeat each types) }
    }
}
