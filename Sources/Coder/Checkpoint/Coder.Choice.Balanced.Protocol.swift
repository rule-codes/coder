#if Checkpoint
    public import Checkpoint

    extension Coder.Choice.Balanced {

        public protocol `Protocol` {
            associatedtype Folded: Coding
            where
                Folded.Input: Checkpoint.`Protocol`,
                Folded.Output: Escapable,
                Folded.Buffer: Checkpoint.`Protocol`,
                Folded.Failure: Equatable

            func folded(absent: Folded.Failure) -> Folded
        }
    }
#endif
