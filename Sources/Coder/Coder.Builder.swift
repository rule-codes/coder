extension Coder {
    @resultBuilder
    public struct Builder<Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable> {}
}

extension Coder.Builder where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
    @inlinable public static func buildExpression<C: Coding & ~Copyable>(_ coder: consuming C) -> C
    where
        C.Input == Input,
        C.Buffer == Buffer,
        C.Input: ~Copyable & ~Escapable,
        C.Output: ~Copyable & ~Escapable,
        C.Buffer: ~Copyable & ~Escapable
    { coder }
    @inlinable public static func buildBlock<C: Coding & ~Copyable>(_ coder: consuming C) -> C
    where
        C.Input == Input,
        C.Buffer == Buffer,
        C.Input: ~Copyable & ~Escapable,
        C.Output: ~Copyable & ~Escapable,
        C.Buffer: ~Copyable & ~Escapable
    { coder }
    @inlinable public static func buildPartialBlock<C: Coding & ~Copyable>(first: consuming C) -> C
    where
        C.Input == Input,
        C.Buffer == Buffer,
        C.Input: ~Copyable & ~Escapable,
        C.Output: ~Copyable & ~Escapable,
        C.Buffer: ~Copyable & ~Escapable
    { first }
}

#if Either
    public import Either

    extension Coder.Builder
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
        @inlinable
        public static func buildExpression<L: Coding & ~Copyable, R: Coding & ~Copyable>(
            _ either: consuming Either<L, R>
        ) -> Either<L, R>.Coder
        where
            L.Buffer == Buffer,
            R.Buffer == Buffer,
            L.Buffer: ~Copyable & ~Escapable,
            R.Buffer: ~Copyable & ~Escapable,
            L.Input == Input,
            R.Input == Input,
            L.Output == R.Output,
            L.Input: ~Copyable & ~Escapable,
            R.Input: ~Copyable & ~Escapable,
            L.Output: ~Copyable & ~Escapable,
            R.Output: ~Copyable & ~Escapable
        {
            .init(either)
        }

        @inlinable
        public static func buildEither<
            First: Coding & ~Copyable,
            Second: Coding & ~Copyable
        >(
            first: consuming First
        ) -> Either<First, Second>.Coder
        where
            First.Buffer == Buffer,
            Second.Buffer == Buffer,
            First.Buffer: ~Copyable & ~Escapable,
            Second.Buffer: ~Copyable & ~Escapable,
            First.Input == Input,
            Second.Input == Input,
            First.Input: ~Copyable & ~Escapable,
            Second.Input: ~Copyable & ~Escapable,
            First.Output == Second.Output,
            First.Output: ~Copyable & ~Escapable,
            Second.Output: ~Copyable & ~Escapable
        {
            .init(.left(first))
        }

        @inlinable
        public static func buildEither<
            First: Coding & ~Copyable,
            Second: Coding & ~Copyable
        >(
            second: consuming Second
        ) -> Either<First, Second>.Coder
        where
            First.Buffer == Buffer,
            Second.Buffer == Buffer,
            First.Buffer: ~Copyable & ~Escapable,
            Second.Buffer: ~Copyable & ~Escapable,
            First.Input == Input,
            Second.Input == Input,
            First.Input: ~Copyable & ~Escapable,
            Second.Input: ~Copyable & ~Escapable,
            First.Output == Second.Output,
            First.Output: ~Copyable & ~Escapable,
            Second.Output: ~Copyable & ~Escapable
        {
            .init(.right(second))
        }
    }

#endif

#if Either
    extension Coder.Builder
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
        @inlinable public static func buildOptional<C: Coding>(
            _ coder: C?
        ) -> Swift::Optional<C>.Coder
        where
            C.Input == Input,
            C.Buffer == Buffer,
            C.Input: ~Copyable & ~Escapable,
            C.Output: ~Copyable & Escapable,
            C.Buffer: ~Copyable & ~Escapable
        { .init(coder) }
    }
#endif

#if Pair
    public import Pair
    extension Coder.Builder
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair<A, N>.Coder<N.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Failure == Never
        {
            .init(accumulated, next, failure: { $0.value })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair<A, N>.Coder<A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            N.Failure == Never
        {
            .init(accumulated, next, failure: { $0.value })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair<A, N>.Coder<Never>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Failure == Never,
            N.Failure == Never
        {
            .init(accumulated, next, failure: Either.merge)
        }
    }
#endif

#if Skip
    public import Skip
    extension Coder.Builder
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<A.Output, Void>.Coder<A, N, N.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            N.Output == Void,
            A.Failure == Never
        {
            .init(accumulated, next, failure: { $0.value })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<A.Output, Void>.Coder<A, N, A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            N.Output == Void,
            N.Failure == Never
        {
            .init(accumulated, next, failure: { $0.value })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<A.Output, Void>.Coder<A, N, Never>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            N.Output == Void,
            A.Failure == Never,
            N.Failure == Never
        {
            .init(accumulated, next, failure: Either.merge)
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<N.Output, Void>.Coder<N, A, N.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            A.Failure == Never
        {
            .init(next, accumulated, leading: true, failure: { $0.value })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<N.Output, Void>.Coder<N, A, A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            N.Failure == Never
        {
            .init(next, accumulated, leading: true, failure: { $0.value })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<N.Output, Void>.Coder<N, A, Never>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            A.Failure == Never,
            N.Failure == Never
        {
            .init(next, accumulated, leading: true, failure: Either.merge)
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<Void, Void>.Coder<A, N, N.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            N.Output == Void,
            A.Failure == Never
        {
            .init(accumulated, next, failure: { $0.value })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<Void, Void>.Coder<A, N, A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            N.Output == Void,
            N.Failure == Never
        {
            .init(accumulated, next, failure: { $0.value })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<Void, Void>.Coder<A, N, Never>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            N.Output == Void,
            A.Failure == Never,
            N.Failure == Never
        {
            .init(accumulated, next, failure: Either.merge)
        }
    }
#endif

#if Pair
    public import Pair
    public import Either
    extension Coder.Builder
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair<A, N>.Coder<Either<A.Failure, N.Failure>>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable
        {
            .init(accumulated, next, failure: { $0 })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Pair<A, N>.Coder<A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Failure == N.Failure
        {
            .init(accumulated, next, failure: Either.merge)
        }
    }
#endif

#if Skip
    public import Skip
    public import Either
    extension Coder.Builder
    where Input: ~Copyable & ~Escapable, Buffer: ~Copyable & ~Escapable {
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<A.Output, Void>.Coder<A, N, Either<A.Failure, N.Failure>>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            N.Output == Void
        {
            .init(accumulated, next, leading: false, failure: { $0 })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<A.Output, Void>.Coder<A, N, A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            N.Output == Void,
            A.Failure == N.Failure
        {
            .init(accumulated, next, leading: false, failure: Either.merge)
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<N.Output, Void>.Coder<N, A, Either<A.Failure, N.Failure>>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void
        {
            .init(next, accumulated, leading: true, failure: { $0.swapped() })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<N.Output, Void>.Coder<N, A, A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            A.Failure == N.Failure
        {
            .init(next, accumulated, leading: true, failure: Either.merge)
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<Void, Void>.Coder<A, N, Either<A.Failure, N.Failure>>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            N.Output == Void
        {
            .init(accumulated, next, failure: { $0 })
        }
        @inlinable
        public static func buildPartialBlock<A: Coding & ~Copyable, N: Coding & ~Copyable>(
            accumulated: consuming A,
            next: consuming N
        ) -> Skip<Void, Void>.Coder<A, N, A.Failure>
        where
            A.Input == Input,
            N.Input == Input,
            A.Buffer == Buffer,
            N.Buffer == Buffer,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            N.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable,
            A.Output == Void,
            N.Output == Void,
            A.Failure == N.Failure
        {
            .init(accumulated, next, failure: Either.merge)
        }
    }
#endif

extension Coder.Builder: Swift.Sendable where Input: Swift.Sendable, Buffer: Swift.Sendable {}
extension Coder.Builder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
extension Coder.Builder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
