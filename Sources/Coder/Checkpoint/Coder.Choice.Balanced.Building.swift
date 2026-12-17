#if Checkpoint
    extension Coder.Choice.Balanced {

        public protocol Building {}
    }

    extension Coder.Choice.Balanced.Building {

        @inlinable
        public static func buildPartialBlock<T0, Next>(
            accumulated count: Coder.Choice.Balanced.Top<T0>,
            next: Next
        ) -> Coder.Choice.Balanced.Vacant<Coder.Choice.Balanced.Top<Coder.Choice.Balanced.Pair<T0, Next>>> {
            Coder.Choice.Balanced.Vacant(Coder.Choice.Balanced.Top(Coder.Choice.Balanced.Pair(count.tree, next)))
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, Next>(
            accumulated count: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Top<T1>>,
            next: Next
        ) -> Coder.Choice.Balanced.Vacant<Coder.Choice.Balanced.Vacant<Coder.Choice.Balanced.Top<Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>> {
            Coder.Choice.Balanced.Vacant(Coder.Choice.Balanced.Vacant(Coder.Choice.Balanced.Top(Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next)))))
        }

        @inlinable
        public static func buildPartialBlock<T0, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Vacant<Higher>>,
            next: Next
        ) -> Coder.Choice.Balanced.Vacant<Coder.Choice.Balanced.Full<Coder.Choice.Balanced.Pair<T0, Next>, Higher>> {
            Coder.Choice.Balanced.Vacant(Coder.Choice.Balanced.Full(Coder.Choice.Balanced.Pair(count.tree, next), count.higher.higher))
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, Next>(
            accumulated count: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Top<T2>>>,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<Coder.Choice.Balanced.Top<Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>>
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Top(Coder.Choice.Balanced.Pair(count.higher.higher.tree, Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))))
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Vacant<Higher>>>,
            next: Next
        ) -> Coder.Choice.Balanced.Vacant<Coder.Choice.Balanced.Vacant<Coder.Choice.Balanced.Full<Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>, Higher>>> {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(Coder.Choice.Balanced.Full(Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next)), count.higher.higher.higher))
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, Next>(
            accumulated count: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Top<T3>>>>,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Top<Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>>
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Top(
                                Coder.Choice.Balanced.Pair(
                                    count.higher.higher.higher.tree,
                                    Coder.Choice.Balanced.Pair(count.higher.higher.tree, Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next)))
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Vacant<Higher>>>>,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<Coder.Choice.Balanced.Full<Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>, Higher>>
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Full(
                            Coder.Choice.Balanced.Pair(count.higher.higher.tree, Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))),
                            count.higher.higher.higher.higher
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, Next>(
            accumulated count: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Top<T4>>>>>,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Top<
                                    Coder.Choice.Balanced.Pair<T4, Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>>
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Top(
                                    Coder.Choice.Balanced.Pair(
                                        count.higher.higher.higher.higher.tree,
                                        Coder.Choice.Balanced.Pair(
                                            count.higher.higher.higher.tree,
                                            Coder.Choice.Balanced.Pair(count.higher.higher.tree, Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next)))
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Vacant<Higher>>>>>,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Full<Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>, Higher>
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Full(
                                Coder.Choice.Balanced.Pair(
                                    count.higher.higher.higher.tree,
                                    Coder.Choice.Balanced.Pair(count.higher.higher.tree, Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next)))
                                ),
                                count.higher.higher.higher.higher.higher
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Top<T5>>>>>
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Top<
                                        Coder.Choice.Balanced.Pair<
                                            T5,
                                            Coder.Choice.Balanced.Pair<
                                                T4, Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Top(
                                        Coder.Choice.Balanced.Pair(
                                            count.higher.higher.higher.higher.higher.tree,
                                            Coder.Choice.Balanced.Pair(
                                                count.higher.higher.higher.higher.tree,
                                                Coder.Choice.Balanced.Pair(
                                                    count.higher.higher.higher.tree,
                                                    Coder.Choice.Balanced.Pair(count.higher.higher.tree, Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next)))
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0, Coder.Choice.Balanced.Full<T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Vacant<Higher>>>>>
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Full<
                                    Coder.Choice.Balanced.Pair<
                                        T4, Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>
                                    >, Higher
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Full(
                                    Coder.Choice.Balanced.Pair(
                                        count.higher.higher.higher.higher.tree,
                                        Coder.Choice.Balanced.Pair(
                                            count.higher.higher.higher.tree,
                                            Coder.Choice.Balanced.Pair(count.higher.higher.tree, Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next)))
                                        )
                                    ),
                                    count.higher.higher.higher.higher.higher.higher
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Top<T6>>>>>
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Top<
                                            Coder.Choice.Balanced.Pair<
                                                T6,
                                                Coder.Choice.Balanced.Pair<
                                                    T5,
                                                    Coder.Choice.Balanced.Pair<
                                                        T4, Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>
                                                    >
                                                >
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Top(
                                            Coder.Choice.Balanced.Pair(
                                                count.higher.higher.higher.higher.higher.higher.tree,
                                                Coder.Choice.Balanced.Pair(
                                                    count.higher.higher.higher.higher.higher.tree,
                                                    Coder.Choice.Balanced.Pair(
                                                        count.higher.higher.higher.higher.tree,
                                                        Coder.Choice.Balanced.Pair(
                                                            count.higher.higher.higher.tree,
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                            )
                                                        )
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1, Coder.Choice.Balanced.Full<T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Vacant<Higher>>>>>
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Full<
                                        Coder.Choice.Balanced.Pair<
                                            T5,
                                            Coder.Choice.Balanced.Pair<
                                                T4, Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>
                                            >
                                        >, Higher
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Full(
                                        Coder.Choice.Balanced.Pair(
                                            count.higher.higher.higher.higher.higher.tree,
                                            Coder.Choice.Balanced.Pair(
                                                count.higher.higher.higher.higher.tree,
                                                Coder.Choice.Balanced.Pair(
                                                    count.higher.higher.higher.tree,
                                                    Coder.Choice.Balanced.Pair(count.higher.higher.tree, Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next)))
                                                )
                                            )
                                        ),
                                        count.higher.higher.higher.higher.higher.higher.higher
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, T7, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1,
                    Coder.Choice.Balanced.Full<
                        T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Top<T7>>>>>
                    >
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Vacant<
                                            Coder.Choice.Balanced.Top<
                                                Coder.Choice.Balanced.Pair<
                                                    T7,
                                                    Coder.Choice.Balanced.Pair<
                                                        T6,
                                                        Coder.Choice.Balanced.Pair<
                                                            T5,
                                                            Coder.Choice.Balanced.Pair<
                                                                T4, Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>
                                                            >
                                                        >
                                                    >
                                                >
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Vacant(
                                            Coder.Choice.Balanced.Top(
                                                Coder.Choice.Balanced.Pair(
                                                    count.higher.higher.higher.higher.higher.higher.higher.tree,
                                                    Coder.Choice.Balanced.Pair(
                                                        count.higher.higher.higher.higher.higher.higher.tree,
                                                        Coder.Choice.Balanced.Pair(
                                                            count.higher.higher.higher.higher.higher.tree,
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(
                                                                    count.higher.higher.higher.tree,
                                                                    Coder.Choice.Balanced.Pair(
                                                                        count.higher.higher.tree,
                                                                        Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                                    )
                                                                )
                                                            )
                                                        )
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1,
                    Coder.Choice.Balanced.Full<
                        T2, Coder.Choice.Balanced.Full<T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Vacant<Higher>>>>>
                    >
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Full<
                                            Coder.Choice.Balanced.Pair<
                                                T6,
                                                Coder.Choice.Balanced.Pair<
                                                    T5,
                                                    Coder.Choice.Balanced.Pair<
                                                        T4, Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>
                                                    >
                                                >
                                            >, Higher
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Full(
                                            Coder.Choice.Balanced.Pair(
                                                count.higher.higher.higher.higher.higher.higher.tree,
                                                Coder.Choice.Balanced.Pair(
                                                    count.higher.higher.higher.higher.higher.tree,
                                                    Coder.Choice.Balanced.Pair(
                                                        count.higher.higher.higher.higher.tree,
                                                        Coder.Choice.Balanced.Pair(
                                                            count.higher.higher.higher.tree,
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                            )
                                                        )
                                                    )
                                                )
                                            ),
                                            count.higher.higher.higher.higher.higher.higher.higher.higher
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, T7, T8, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1,
                    Coder.Choice.Balanced.Full<
                        T2,
                        Coder.Choice.Balanced.Full<
                            T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Top<T8>>>>>
                        >
                    >
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Vacant<
                                            Coder.Choice.Balanced.Vacant<
                                                Coder.Choice.Balanced.Top<
                                                    Coder.Choice.Balanced.Pair<
                                                        T8,
                                                        Coder.Choice.Balanced.Pair<
                                                            T7,
                                                            Coder.Choice.Balanced.Pair<
                                                                T6,
                                                                Coder.Choice.Balanced.Pair<
                                                                    T5,
                                                                    Coder.Choice.Balanced.Pair<
                                                                        T4,
                                                                        Coder.Choice.Balanced.Pair<
                                                                            T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>
                                                                        >
                                                                    >
                                                                >
                                                            >
                                                        >
                                                    >
                                                >
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Vacant(
                                            Coder.Choice.Balanced.Vacant(
                                                Coder.Choice.Balanced.Top(
                                                    Coder.Choice.Balanced.Pair(
                                                        count.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                        Coder.Choice.Balanced.Pair(
                                                            count.higher.higher.higher.higher.higher.higher.higher.tree,
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.higher.higher.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(
                                                                    count.higher.higher.higher.higher.higher.tree,
                                                                    Coder.Choice.Balanced.Pair(
                                                                        count.higher.higher.higher.higher.tree,
                                                                        Coder.Choice.Balanced.Pair(
                                                                            count.higher.higher.higher.tree,
                                                                            Coder.Choice.Balanced.Pair(
                                                                                count.higher.higher.tree,
                                                                                Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                                            )
                                                                        )
                                                                    )
                                                                )
                                                            )
                                                        )
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, T7, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1,
                    Coder.Choice.Balanced.Full<
                        T2,
                        Coder.Choice.Balanced.Full<
                            T3, Coder.Choice.Balanced.Full<T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Vacant<Higher>>>>>
                        >
                    >
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Vacant<
                                            Coder.Choice.Balanced.Full<
                                                Coder.Choice.Balanced.Pair<
                                                    T7,
                                                    Coder.Choice.Balanced.Pair<
                                                        T6,
                                                        Coder.Choice.Balanced.Pair<
                                                            T5,
                                                            Coder.Choice.Balanced.Pair<
                                                                T4, Coder.Choice.Balanced.Pair<T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>>
                                                            >
                                                        >
                                                    >
                                                >, Higher
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Vacant(
                                            Coder.Choice.Balanced.Full(
                                                Coder.Choice.Balanced.Pair(
                                                    count.higher.higher.higher.higher.higher.higher.higher.tree,
                                                    Coder.Choice.Balanced.Pair(
                                                        count.higher.higher.higher.higher.higher.higher.tree,
                                                        Coder.Choice.Balanced.Pair(
                                                            count.higher.higher.higher.higher.higher.tree,
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(
                                                                    count.higher.higher.higher.tree,
                                                                    Coder.Choice.Balanced.Pair(
                                                                        count.higher.higher.tree,
                                                                        Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                                    )
                                                                )
                                                            )
                                                        )
                                                    )
                                                ),
                                                count.higher.higher.higher.higher.higher.higher.higher.higher.higher
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, T7, T8, T9, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1,
                    Coder.Choice.Balanced.Full<
                        T2,
                        Coder.Choice.Balanced.Full<
                            T3,
                            Coder.Choice.Balanced.Full<
                                T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Full<T8, Coder.Choice.Balanced.Top<T9>>>>>
                            >
                        >
                    >
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Vacant<
                                            Coder.Choice.Balanced.Vacant<
                                                Coder.Choice.Balanced.Vacant<
                                                    Coder.Choice.Balanced.Top<
                                                        Coder.Choice.Balanced.Pair<
                                                            T9,
                                                            Coder.Choice.Balanced.Pair<
                                                                T8,
                                                                Coder.Choice.Balanced.Pair<
                                                                    T7,
                                                                    Coder.Choice.Balanced.Pair<
                                                                        T6,
                                                                        Coder.Choice.Balanced.Pair<
                                                                            T5,
                                                                            Coder.Choice.Balanced.Pair<
                                                                                T4,
                                                                                Coder.Choice.Balanced.Pair<
                                                                                    T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>
                                                                                >
                                                                            >
                                                                        >
                                                                    >
                                                                >
                                                            >
                                                        >
                                                    >
                                                >
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Vacant(
                                            Coder.Choice.Balanced.Vacant(
                                                Coder.Choice.Balanced.Vacant(
                                                    Coder.Choice.Balanced.Top(
                                                        Coder.Choice.Balanced.Pair(
                                                            count.higher.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(
                                                                    count.higher.higher.higher.higher.higher.higher.higher.tree,
                                                                    Coder.Choice.Balanced.Pair(
                                                                        count.higher.higher.higher.higher.higher.higher.tree,
                                                                        Coder.Choice.Balanced.Pair(
                                                                            count.higher.higher.higher.higher.higher.tree,
                                                                            Coder.Choice.Balanced.Pair(
                                                                                count.higher.higher.higher.higher.tree,
                                                                                Coder.Choice.Balanced.Pair(
                                                                                    count.higher.higher.higher.tree,
                                                                                    Coder.Choice.Balanced.Pair(
                                                                                        count.higher.higher.tree,
                                                                                        Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                                                    )
                                                                                )
                                                                            )
                                                                        )
                                                                    )
                                                                )
                                                            )
                                                        )
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, T7, T8, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1,
                    Coder.Choice.Balanced.Full<
                        T2,
                        Coder.Choice.Balanced.Full<
                            T3,
                            Coder.Choice.Balanced.Full<
                                T4, Coder.Choice.Balanced.Full<T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Full<T8, Coder.Choice.Balanced.Vacant<Higher>>>>>
                            >
                        >
                    >
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Vacant<
                                            Coder.Choice.Balanced.Vacant<
                                                Coder.Choice.Balanced.Full<
                                                    Coder.Choice.Balanced.Pair<
                                                        T8,
                                                        Coder.Choice.Balanced.Pair<
                                                            T7,
                                                            Coder.Choice.Balanced.Pair<
                                                                T6,
                                                                Coder.Choice.Balanced.Pair<
                                                                    T5,
                                                                    Coder.Choice.Balanced.Pair<
                                                                        T4,
                                                                        Coder.Choice.Balanced.Pair<
                                                                            T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>
                                                                        >
                                                                    >
                                                                >
                                                            >
                                                        >
                                                    >, Higher
                                                >
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Vacant(
                                            Coder.Choice.Balanced.Vacant(
                                                Coder.Choice.Balanced.Full(
                                                    Coder.Choice.Balanced.Pair(
                                                        count.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                        Coder.Choice.Balanced.Pair(
                                                            count.higher.higher.higher.higher.higher.higher.higher.tree,
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.higher.higher.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(
                                                                    count.higher.higher.higher.higher.higher.tree,
                                                                    Coder.Choice.Balanced.Pair(
                                                                        count.higher.higher.higher.higher.tree,
                                                                        Coder.Choice.Balanced.Pair(
                                                                            count.higher.higher.higher.tree,
                                                                            Coder.Choice.Balanced.Pair(
                                                                                count.higher.higher.tree,
                                                                                Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                                            )
                                                                        )
                                                                    )
                                                                )
                                                            )
                                                        )
                                                    ),
                                                    count.higher.higher.higher.higher.higher.higher.higher.higher.higher.higher
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1,
                    Coder.Choice.Balanced.Full<
                        T2,
                        Coder.Choice.Balanced.Full<
                            T3,
                            Coder.Choice.Balanced.Full<
                                T4,
                                Coder.Choice.Balanced.Full<
                                    T5, Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Full<T8, Coder.Choice.Balanced.Full<T9, Coder.Choice.Balanced.Top<T10>>>>>
                                >
                            >
                        >
                    >
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Vacant<
                                            Coder.Choice.Balanced.Vacant<
                                                Coder.Choice.Balanced.Vacant<
                                                    Coder.Choice.Balanced.Vacant<
                                                        Coder.Choice.Balanced.Top<
                                                            Coder.Choice.Balanced.Pair<
                                                                T10,
                                                                Coder.Choice.Balanced.Pair<
                                                                    T9,
                                                                    Coder.Choice.Balanced.Pair<
                                                                        T8,
                                                                        Coder.Choice.Balanced.Pair<
                                                                            T7,
                                                                            Coder.Choice.Balanced.Pair<
                                                                                T6,
                                                                                Coder.Choice.Balanced.Pair<
                                                                                    T5,
                                                                                    Coder.Choice.Balanced.Pair<
                                                                                        T4,
                                                                                        Coder.Choice.Balanced.Pair<
                                                                                            T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>
                                                                                        >
                                                                                    >
                                                                                >
                                                                            >
                                                                        >
                                                                    >
                                                                >
                                                            >
                                                        >
                                                    >
                                                >
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Vacant(
                                            Coder.Choice.Balanced.Vacant(
                                                Coder.Choice.Balanced.Vacant(
                                                    Coder.Choice.Balanced.Vacant(
                                                        Coder.Choice.Balanced.Top(
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(
                                                                    count.higher.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                                    Coder.Choice.Balanced.Pair(
                                                                        count.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                                        Coder.Choice.Balanced.Pair(
                                                                            count.higher.higher.higher.higher.higher.higher.higher.tree,
                                                                            Coder.Choice.Balanced.Pair(
                                                                                count.higher.higher.higher.higher.higher.higher.tree,
                                                                                Coder.Choice.Balanced.Pair(
                                                                                    count.higher.higher.higher.higher.higher.tree,
                                                                                    Coder.Choice.Balanced.Pair(
                                                                                        count.higher.higher.higher.higher.tree,
                                                                                        Coder.Choice.Balanced.Pair(
                                                                                            count.higher.higher.higher.tree,
                                                                                            Coder.Choice.Balanced.Pair(
                                                                                                count.higher.higher.tree,
                                                                                                Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                                                            )
                                                                                        )
                                                                                    )
                                                                                )
                                                                            )
                                                                        )
                                                                    )
                                                                )
                                                            )
                                                        )
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }

        @inlinable
        public static func buildPartialBlock<T0, T1, T2, T3, T4, T5, T6, T7, T8, T9, Higher, Next>(
            accumulated count: Coder.Choice.Balanced.Full<
                T0,
                Coder.Choice.Balanced.Full<
                    T1,
                    Coder.Choice.Balanced.Full<
                        T2,
                        Coder.Choice.Balanced.Full<
                            T3,
                            Coder.Choice.Balanced.Full<
                                T4,
                                Coder.Choice.Balanced.Full<
                                    T5,
                                    Coder.Choice.Balanced.Full<T6, Coder.Choice.Balanced.Full<T7, Coder.Choice.Balanced.Full<T8, Coder.Choice.Balanced.Full<T9, Coder.Choice.Balanced.Vacant<Higher>>>>>
                                >
                            >
                        >
                    >
                >
            >,
            next: Next
        )
            -> Coder.Choice.Balanced.Vacant<
                Coder.Choice.Balanced.Vacant<
                    Coder.Choice.Balanced.Vacant<
                        Coder.Choice.Balanced.Vacant<
                            Coder.Choice.Balanced.Vacant<
                                Coder.Choice.Balanced.Vacant<
                                    Coder.Choice.Balanced.Vacant<
                                        Coder.Choice.Balanced.Vacant<
                                            Coder.Choice.Balanced.Vacant<
                                                Coder.Choice.Balanced.Vacant<
                                                    Coder.Choice.Balanced.Full<
                                                        Coder.Choice.Balanced.Pair<
                                                            T9,
                                                            Coder.Choice.Balanced.Pair<
                                                                T8,
                                                                Coder.Choice.Balanced.Pair<
                                                                    T7,
                                                                    Coder.Choice.Balanced.Pair<
                                                                        T6,
                                                                        Coder.Choice.Balanced.Pair<
                                                                            T5,
                                                                            Coder.Choice.Balanced.Pair<
                                                                                T4,
                                                                                Coder.Choice.Balanced.Pair<
                                                                                    T3, Coder.Choice.Balanced.Pair<T2, Coder.Choice.Balanced.Pair<T1, Coder.Choice.Balanced.Pair<T0, Next>>>
                                                                                >
                                                                            >
                                                                        >
                                                                    >
                                                                >
                                                            >
                                                        >, Higher
                                                    >
                                                >
                                            >
                                        >
                                    >
                                >
                            >
                        >
                    >
                >
            >
        {
            Coder.Choice.Balanced.Vacant(
                Coder.Choice.Balanced.Vacant(
                    Coder.Choice.Balanced.Vacant(
                        Coder.Choice.Balanced.Vacant(
                            Coder.Choice.Balanced.Vacant(
                                Coder.Choice.Balanced.Vacant(
                                    Coder.Choice.Balanced.Vacant(
                                        Coder.Choice.Balanced.Vacant(
                                            Coder.Choice.Balanced.Vacant(
                                                Coder.Choice.Balanced.Vacant(
                                                    Coder.Choice.Balanced.Full(
                                                        Coder.Choice.Balanced.Pair(
                                                            count.higher.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                            Coder.Choice.Balanced.Pair(
                                                                count.higher.higher.higher.higher.higher.higher.higher.higher.tree,
                                                                Coder.Choice.Balanced.Pair(
                                                                    count.higher.higher.higher.higher.higher.higher.higher.tree,
                                                                    Coder.Choice.Balanced.Pair(
                                                                        count.higher.higher.higher.higher.higher.higher.tree,
                                                                        Coder.Choice.Balanced.Pair(
                                                                            count.higher.higher.higher.higher.higher.tree,
                                                                            Coder.Choice.Balanced.Pair(
                                                                                count.higher.higher.higher.higher.tree,
                                                                                Coder.Choice.Balanced.Pair(
                                                                                    count.higher.higher.higher.tree,
                                                                                    Coder.Choice.Balanced.Pair(
                                                                                        count.higher.higher.tree,
                                                                                        Coder.Choice.Balanced.Pair(count.higher.tree, Coder.Choice.Balanced.Pair(count.tree, next))
                                                                                    )
                                                                                )
                                                                            )
                                                                        )
                                                                    )
                                                                )
                                                            )
                                                        ),
                                                        count.higher.higher.higher.higher.higher.higher.higher.higher.higher.higher.higher
                                                    )
                                                )
                                            )
                                        )
                                    )
                                )
                            )
                        )
                    )
                )
            )
        }
    }
#endif
