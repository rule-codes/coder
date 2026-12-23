#if Checkpoint
    extension Coder.Choice.Balanced {

        public struct Full<Tree, Higher> {
            public let tree: Tree

            public let higher: Higher

            @inlinable
            public init(_ tree: Tree, _ higher: Higher) {
                self.tree = tree
                self.higher = higher
            }
        }
    }

    extension Coder.Choice.Balanced.Full: Coder.Choice.Balanced.`Protocol`
    where
        Tree: Coder.Choice.Balanced.`Protocol`,
        Higher: Coder.Choice.Balanced.`Protocol`,
        Higher.Folded.Input == Tree.Folded.Input,
        Higher.Folded.Output == Tree.Folded.Output,
        Higher.Folded.Buffer == Tree.Folded.Buffer,
        Higher.Folded.Failure == Tree.Folded.Failure
    {
        @inlinable
        public func folded(
            absent: Tree.Folded.Failure
        ) -> Coder.Choice.Two<Higher.Folded, Tree.Folded> {
            .init(higher.folded(absent: absent), tree.folded(absent: absent), absent: absent)
        }
    }

    extension Coder.Choice.Balanced.Full: Swift.Sendable where Tree: Swift.Sendable, Higher: Swift.Sendable {}
    extension Coder.Choice.Balanced.Full: Swift.Equatable where Tree: Swift.Equatable, Higher: Swift.Equatable {}
    extension Coder.Choice.Balanced.Full: Swift.Hashable where Tree: Swift.Hashable, Higher: Swift.Hashable {}
#endif
