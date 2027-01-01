public import Coder

extension Coder {

    public protocol Figure: Equatable {
        static func circle(radius: Double) -> Self
        static func label(_ text: Swift::String, at place: [Int]) -> Self
        static func weight(_ weight: Int?) -> Self
        static var nothing: Self { get }
    }
}
