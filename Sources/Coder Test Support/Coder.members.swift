public import Cardinal
public import Coder

extension Coder {

    public static var members:
        Samples<
            Bool, Swift::String, Double, Float,
            Int, Int8, Int16, Int32, Int64, Int128,
            UInt, UInt8, UInt16, UInt32, UInt64, UInt128,
            Cardinal, Sampled, Coder.Text<Int>, Int?,
            [Swift::String], [UInt8], [[Int]], ContiguousArray<Int>, Set<Int>, InlineArray<3, Int>,
            Range<Int>, PartialRangeUpTo<Int>,
            [Swift::String: Int], [Int: Swift::String], [Sampled: [Int]]
        >
    {
        let doubles: Sample<Double> = Sample([0, 1, -1.5, 0.1, .pi, .leastNonzeroMagnitude, .greatestFiniteMagnitude])
        let floats: Sample<Float> = Sample([0, 1, -1.5, 0.1, .pi, .leastNonzeroMagnitude, .greatestFiniteMagnitude])
        let texts: Sample<Swift::String> = Sample(["", "plain", "\"\\/\u{0}\n", "é 🎬", Swift::String(repeating: "long ", count: 100)])
        let counts: Sample<Cardinal> = Sample([0, 23, 24, 65_536])
        let cases: Sample<Sampled> = Sample([.first, .second])
        let numbered: Sample<Coder.Text<Int>> = Sample([Coder.Text(12) { (value: Int) in "\(value)" }]) { one, other in
            one.text == other.text && one.value == other.value
        }
        let optionals: Sample<Int?> = Sample([nil, 0, -7])
        let lists: Sample<[Swift::String]> = Sample([[], ["a", ""]])
        let octets: Sample<[UInt8]> = Sample([[], [0, 255]])
        let nested: Sample<[[Int]]> = Sample([[], [[], [1, -1]]])
        let contiguous: Sample<ContiguousArray<Int>> = Sample([[], [3, 1, 2]])
        let sets: Sample<Set<Int>> = Sample([[], [3, 1, 2]])
        let inline: Sample<InlineArray<3, Int>> = Sample([[1, 2, 3]]) { one, other in one.indices.allSatisfy { one[$0] == other[$0] } }
        let ranges: Sample<Range<Int>> = Sample([0..<0, -3..<7])
        let upper: Sample<PartialRangeUpTo<Int>> = Sample([..<0, ..<7]) { $0.upperBound == $1.upperBound }
        let named: Sample<[Swift::String: Int]> = Sample([[:], ["b": 1, "a": 2, "é": 3]])
        let numbers: Sample<[Int: Swift::String]> = Sample([[:], [-1: "a", 300: "b"]])
        let keyed: Sample<[Sampled: [Int]]> = Sample([[.first: [1], .second: []]])
        return Samples(
            Sample([false, true]),
            texts,
            doubles,
            floats,
            integers(),
            integers(),
            integers(),
            integers(),
            integers(),
            integers(),
            integers(),
            integers(),
            integers(),
            integers(),
            integers(),
            integers(),
            counts,
            cases,
            numbered,
            optionals,
            lists,
            octets,
            nested,
            contiguous,
            sets,
            inline,
            ranges,
            upper,
            named,
            numbers,
            keyed
        )
    }

    private static func integers<Number: FixedWidthInteger>() -> Sample<Number> { Sample([.min, 0, 1, 100, .max]) }
}
