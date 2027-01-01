public import Coder

extension Coder {

    public protocol Signal: Equatable {
        static var red: Self { get }
        static var green: Self { get }
    }
}
