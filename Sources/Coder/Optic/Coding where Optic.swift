#if Optic
    public import Optic

    extension Coding
    where
        Self: ~Copyable,
        Input: ~Copyable & ~Escapable,
        Output: ~Copyable & Escapable,
        Buffer: ~Copyable & ~Escapable
    {

        @inlinable public consuming func map<Focus>(
            _ isomorphism: Optic<Output, Output, Focus, Focus>.Isomorphism
        ) -> Optic<Output, Output, Focus, Focus>.Isomorphism.Coder<Self> {
            .init(self, isomorphism)
        }

        @inlinable
        public consuming func map<
            Focus,
            ForwardFailure: Swift::Error,
            BackwardFailure: Swift::Error
        >(
            _ adapter: Optic<Output, Output, Focus, Focus>.Adapter<ForwardFailure, BackwardFailure>,
            forwardFailure: @escaping (ForwardFailure) -> Failure,
            backwardFailure: @escaping (BackwardFailure) -> Failure
        ) -> Optic<Output, Output, Focus, Focus>.Adapter<ForwardFailure, BackwardFailure>.Coder<Self> {
            .init(self, adapter, forwardFailure: forwardFailure, backwardFailure: backwardFailure)
        }

        @inlinable
        public consuming func map<
            Focus,
            ForwardFailure: Swift::Error,
            BackwardFailure: Swift::Error
        >(
            _ partial: Optic<Output, Output, Focus, Focus>.Isomorphism.Partial<
                ForwardFailure, BackwardFailure
            >,
            forwardFailure: @escaping (ForwardFailure) -> Failure,
            backwardFailure: @escaping (BackwardFailure) -> Failure
        ) -> Optic<Output, Output, Focus, Focus>.Adapter<ForwardFailure, BackwardFailure>.Coder<Self> {
            map(partial.adapter, forwardFailure: forwardFailure, backwardFailure: backwardFailure)
        }
    }
#endif
