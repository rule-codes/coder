public import Coder

extension Coder {
    public enum Laws {}
}

extension Coder.Laws {
    public static func rereads<C: Coding>(_ coder: C, _ value: C.Output) -> Bool
    where C.Input == C.Buffer, C.Input: RangeReplaceableCollection, C.Output: Equatable & Copyable & Escapable {
        var buffer = C.Input()
        do throws(C.Failure) {
            try coder.serialize(value, into: &buffer)
            let read = try coder.parse(&buffer)
            return read == value && buffer.isEmpty
        } catch {
            return false
        }
    }

    public static func rereads<T: Coder.Textual & Equatable>(_ value: T) -> Bool {
        do throws(Coder.Refusal) {
            return try T(coded: value.coded) == value
        } catch {
            return false
        }
    }

    public static func distinct<S: Coder.Signal>(_: S.Type) -> Bool {
        S.red != S.green
    }

    public static func distinct<R: Coder.Ranked>(_: R.Type) -> Bool {
        R.low != R.high && R(rawValue: R.low.rawValue) == R.low && R(rawValue: R.high.rawValue) == R.high
    }

    public static func distinct<F: Coder.Figure>(_: F.Type) -> Bool {
        let figures: [F] = [
            .circle(radius: 2.5), .label("x", at: [1, 2]), .weight(3), .weight(nil), .nothing,
        ]
        return figures.indices.allSatisfy { index in figures.firstIndex(of: figures[index]) == index }
    }

    public static func names<F: Coder.Format>(
        _: F.Type,
        _ name: Coder.Name,
        reading input: (F.Buffer) -> F.Input
    ) -> Bool where F.Buffer: RangeReplaceableCollection {
        var buffer = F.Buffer()
        do throws(F.Failure) {
            try F.write(name, into: &buffer)
            var written = input(buffer)
            guard let key = try F.name(&written) else { return false }
            return F.matches(key, name)
        } catch {
            return false
        }
    }
}

#if Checkpoint
    extension Coder.Laws {
        public static func folds<Count: Coder.Choice.Balanced.`Protocol`>(
            _ count: Count,
            absent: Count.Folded.Failure,
            on input: Count.Folded.Input
        ) -> Bool where Count.Folded.Input: Equatable & Copyable, Count.Folded.Output: Equatable & Copyable & Escapable {
            var first = input
            var second = input
            let one = count.folded(absent: absent)
            let other = count.folded(absent: absent)
            let read = Result { () throws(Count.Folded.Failure) -> Count.Folded.Output in try one.parse(&first) }
            let again = Result { () throws(Count.Folded.Failure) -> Count.Folded.Output in try other.parse(&second) }
            return read == again && first == second
        }

        public static func orders<Block: Coder.Choice.Balanced.Building, Alternative: Coding>(
            _: Block.Type,
            _ earlier: Alternative,
            _ later: Alternative,
            absent: Alternative.Failure,
            on input: Alternative.Input
        ) -> Bool
        where
            Alternative.Input: Checkpoint.`Protocol` & Equatable & Copyable,
            Alternative.Output: Equatable & Copyable & Escapable,
            Alternative.Buffer: Checkpoint.`Protocol`,
            Alternative.Failure: Equatable
        {
            let choice = Block.buildPartialBlock(
                accumulated: Coder.Choice.Balanced.Top(Coder.Choice.Balanced.Leaf(earlier)),
                next: Coder.Choice.Balanced.Leaf(later)
            ).folded(absent: absent)
            var chosen = input
            let read = Result { () throws(Alternative.Failure) -> Alternative.Output in try choice.parse(&chosen) }
            var rest = input
            var expected = Result { () throws(Alternative.Failure) -> Alternative.Output in try earlier.parse(&rest) }
            if case .failure = expected {
                rest = input
                expected = Result { () throws(Alternative.Failure) -> Alternative.Output in try later.parse(&rest) }
            }
            switch (expected, read) {
            case (.success(let wanted), .success(let found)):
                return wanted == found && rest == chosen

            case (.failure, .failure):
                return true

            default:
                return false
            }
        }
    }
#endif
