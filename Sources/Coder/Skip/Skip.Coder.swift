#if Skip
    public import Either
    public import Skip

    extension Skip where Kept: ~Copyable, Dropped == Void {

        public struct Coder<A: Coding & ~Copyable, N: Coding & ~Copyable, Failure: Swift::Error>:
            Coding,
            ~Copyable
        where
            A.Input == N.Input,
            A.Buffer == N.Buffer,
            A.Output == Kept,
            N.Output == Void,
            A.Input: ~Copyable & ~Escapable,
            N.Input: ~Copyable & ~Escapable,
            A.Output: ~Copyable & Escapable,
            A.Buffer: ~Copyable & ~Escapable,
            N.Buffer: ~Copyable & ~Escapable
        {
            public let kept: A
            public let dropped: N
            public let leading: Bool
            @usableFromInline internal let failure: (Either<A.Failure, N.Failure>) -> Failure
            @inlinable public init(
                _ kept: consuming A,
                _ dropped: consuming N,
                leading: Bool = false,
                failure: @escaping (Either<A.Failure, N.Failure>) -> Failure
            ) {
                self.kept = kept
                self.dropped = dropped
                self.leading = leading
                self.failure = failure
            }
        }
    }

    extension Skip.Coder
    where
        Kept: ~Copyable,
        A: ~Copyable,
        N: ~Copyable,
        A.Input: ~Copyable & ~Escapable,
        N.Input: ~Copyable & ~Escapable,
        A.Output: ~Copyable,
        A.Buffer: ~Copyable & ~Escapable,
        N.Buffer: ~Copyable & ~Escapable
    {
        public typealias Input = A.Input

        public typealias Output = A.Output

        public typealias Buffer = A.Buffer

        @inlinable public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            if leading {
                do throws(N.Failure) { try dropped.parse(&input) } catch {
                    throw failure(.right(error))
                }
            }
            let output: Output
            do throws(A.Failure) { output = try kept.parse(&input) } catch {
                throw failure(.left(error))
            }
            if !leading {
                do throws(N.Failure) { try dropped.parse(&input) } catch {
                    throw failure(.right(error))
                }
            }
            return output
        }

        @inlinable public borrowing func serialize(
            _ output: borrowing Output,
            into buffer: inout Buffer
        )
            throws(Failure)
        {
            if leading {
                do throws(N.Failure) { try dropped.serialize((), into: &buffer) } catch {
                    throw failure(.right(error))
                }
            }
            do throws(A.Failure) { try kept.serialize(output, into: &buffer) } catch {
                throw failure(.left(error))
            }
            if !leading {
                do throws(N.Failure) { try dropped.serialize((), into: &buffer) } catch {
                    throw failure(.right(error))
                }
            }
        }
    }
    extension Skip.Coder: Copyable
    where
        Kept: ~Copyable,
        Dropped == Void,
        A: Coding & Copyable,
        N: Coding & Copyable,
        A.Input: ~Copyable & ~Escapable,
        N.Input: ~Copyable & ~Escapable,
        A.Output: ~Copyable & Escapable,
        A.Buffer: ~Copyable & ~Escapable,
        N.Buffer: ~Copyable & ~Escapable
    {}
#endif
