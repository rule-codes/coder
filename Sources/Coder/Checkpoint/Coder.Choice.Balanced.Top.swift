#if Checkpoint
    extension Coder.Choice.Balanced {

        public struct Top<Tree> {
            public let tree: Tree

            @inlinable
            public init(_ tree: Tree) {
                self.tree = tree
            }
        }
    }

    extension Coder.Choice.Balanced.Top: Coder.Choice.Balanced.`Protocol`
    where Tree: Coder.Choice.Balanced.`Protocol` {
        @inlinable
        public func folded(absent: Tree.Folded.Failure) -> Tree.Folded {
            tree.folded(absent: absent)
        }
    }
#endif
