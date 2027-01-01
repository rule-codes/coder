public import Coder

extension Coder {

    public static func cases<Figure: Coder.Figure, Signal: Coder.Signal, Word: Coder.Ranked, Number: Coder.Ranked>(
        _ figure: Figure.Type,
        _ signal: Signal.Type,
        _ word: Word.Type,
        _ number: Number.Type
    ) -> Samples<Figure, Signal, Word, Number> where Word.RawValue == Swift::String, Number.RawValue == Int {
        Samples(
            Sample([.circle(radius: 2.5), .label("x", at: [1, 2]), .weight(3), .weight(nil), .nothing]),
            Sample([.red, .green]),
            Sample([.low, .high]),
            Sample([.low, .high])
        )
    }
}
