public import Coder

extension Coder {

    public protocol Ranked: Equatable, RawRepresentable {
        static var low: Self { get }
        static var high: Self { get }
    }
}
