public import Coder

extension Coder {

    public struct Sample<Value> {
        public let values: [Value]
        public let isSame: (Value, Value) -> Bool

        public init(_ values: [Value], isSame: @escaping (Value, Value) -> Bool) {
            self.values = values
            self.isSame = isSame
        }
    }
}

extension Coder.Sample where Value: Equatable {

    public init(_ values: [Value]) { self.init(values, isSame: ==) }
}
