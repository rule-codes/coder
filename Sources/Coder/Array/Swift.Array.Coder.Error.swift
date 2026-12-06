public import Cardinal

extension Swift::Array.Coder {
    public enum Error: Swift::Error {

        case count(Cardinal.Coder.Error)

        case element(Element.Failure)
    }
}
