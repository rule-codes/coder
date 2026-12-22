#if Either
    public import Either

    extension Either where Left == Right {
        @inlinable
        internal static var merge: (Self) -> Left {
            { either in
                switch either {
                case .left(let value), .right(let value): value
                }
            }
        }
    }
#endif
