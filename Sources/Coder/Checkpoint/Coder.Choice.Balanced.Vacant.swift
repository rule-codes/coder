#if Checkpoint
    extension Coder.Choice.Balanced {

        public struct Vacant<Higher> {
            public let higher: Higher

            @inlinable
            public init(_ higher: Higher) {
                self.higher = higher
            }
        }
    }

    extension Coder.Choice.Balanced.Vacant: Coder.Choice.Balanced.`Protocol`
    where Higher: Coder.Choice.Balanced.`Protocol` {
        @inlinable
        public func folded(absent: Higher.Folded.Failure) -> Higher.Folded {
            higher.folded(absent: absent)
        }
    }

    extension Coder.Choice.Balanced.Vacant: Swift.Sendable where Higher: Swift.Sendable {}
    extension Coder.Choice.Balanced.Vacant: Swift.Equatable where Higher: Swift.Equatable {}
    extension Coder.Choice.Balanced.Vacant: Swift.Hashable where Higher: Swift.Hashable {}
#endif
