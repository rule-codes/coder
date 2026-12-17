#if Checkpoint
    extension Coder.Choice.Balanced {

        public struct Pair<Earlier, Later> {
            public let earlier: Earlier

            public let later: Later

            @inlinable
            public init(_ earlier: Earlier, _ later: Later) {
                self.earlier = earlier
                self.later = later
            }
        }
    }

    extension Coder.Choice.Balanced.Pair: Coder.Choice.Balanced.`Protocol`
    where
        Earlier: Coder.Choice.Balanced.`Protocol`,
        Later: Coder.Choice.Balanced.`Protocol`,
        Earlier.Folded.Input == Later.Folded.Input,
        Earlier.Folded.Output == Later.Folded.Output,
        Earlier.Folded.Buffer == Later.Folded.Buffer,
        Earlier.Folded.Failure == Later.Folded.Failure
    {
        @inlinable
        public func folded(
            absent: Earlier.Folded.Failure
        ) -> Coder.Choice.Two<Earlier.Folded, Later.Folded> {
            .init(earlier.folded(absent: absent), later.folded(absent: absent), absent: absent)
        }
    }
#endif
