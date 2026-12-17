#if Checkpoint
    public import Checkpoint

    extension Coder.Choice.Balanced {

        public struct Leaf<Alternative> {
            public let alternative: Alternative

            @inlinable
            public init(_ alternative: Alternative) {
                self.alternative = alternative
            }
        }
    }

    extension Coder.Choice.Balanced.Leaf: Coder.Choice.Balanced.`Protocol`
    where
        Alternative: Coding,
        Alternative.Input: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
        Alternative.Output: ~Copyable & Escapable,
        Alternative.Buffer: Checkpoint.`Protocol` & ~Copyable & ~Escapable,
        Alternative.Failure: Equatable
    {
        @inlinable
        public func folded(absent: Alternative.Failure) -> Alternative {
            alternative
        }
    }
#endif
