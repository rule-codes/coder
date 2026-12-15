#if Optic && Pair
    public import Map
    public import Optic
    public import Pair

    extension Optic.Case.Coder
    where Input: ~Copyable & ~Escapable, Source: Copyable, Content.Buffer: ~Copyable & ~Escapable {

        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B>(
            _ prism: Optic::Optic<Source, Source, Focus, Focus>.Prism,
            _ fold: Optic::Optic<Source, Source, Focus, Focus>.Fold,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<A, B>,
            Focus == (A, B),
            Content == Map<Pair<A, B>, (A, B), Parts.Failure>.Coder<Parts>
        {
            self.init(prism, fold, absent: absent) {
                content().map(to: { pair in (pair.first, pair.second) }, from: { values in Pair(values.0, values.1) })
            }
        }

        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B, C>(
            _ prism: Optic::Optic<Source, Source, Focus, Focus>.Prism,
            _ fold: Optic::Optic<Source, Source, Focus, Focus>.Fold,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<Pair<A, B>, C>,
            Focus == (A, B, C),
            Content == Map<Pair<Pair<A, B>, C>, (A, B, C), Parts.Failure>.Coder<Parts>
        {
            self.init(prism, fold, absent: absent) {
                content().map(
                    to: { pair in (pair.first.first, pair.first.second, pair.second) },
                    from: { values in Pair(Pair(values.0, values.1), values.2) }
                )
            }
        }

        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B, C, D>(
            _ prism: Optic::Optic<Source, Source, Focus, Focus>.Prism,
            _ fold: Optic::Optic<Source, Source, Focus, Focus>.Fold,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<Pair<Pair<A, B>, C>, D>,
            Focus == (A, B, C, D),
            Content == Map<Pair<Pair<Pair<A, B>, C>, D>, (A, B, C, D), Parts.Failure>.Coder<Parts>
        {
            self.init(prism, fold, absent: absent) {
                content().map(
                    to: { pair in (pair.first.first.first, pair.first.first.second, pair.first.second, pair.second) },
                    from: { values in Pair(Pair(Pair(values.0, values.1), values.2), values.3) }
                )
            }
        }

        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B>(
            _ case: Optic::Optic<Source, Source, Focus, Focus>.Case,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<A, B>,
            Focus == (A, B),
            Content == Map<Pair<A, B>, (A, B), Parts.Failure>.Coder<Parts>
        {
            self.init(`case`.prism, `case`.fold, absent: absent, content: content)
        }

        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B, C>(
            _ case: Optic::Optic<Source, Source, Focus, Focus>.Case,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<Pair<A, B>, C>,
            Focus == (A, B, C),
            Content == Map<Pair<Pair<A, B>, C>, (A, B, C), Parts.Failure>.Coder<Parts>
        {
            self.init(`case`.prism, `case`.fold, absent: absent, content: content)
        }

        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B, C, D>(
            _ case: Optic::Optic<Source, Source, Focus, Focus>.Case,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<Pair<Pair<A, B>, C>, D>,
            Focus == (A, B, C, D),
            Content == Map<Pair<Pair<Pair<A, B>, C>, D>, (A, B, C, D), Parts.Failure>.Coder<Parts>
        {
            self.init(`case`.prism, `case`.fold, absent: absent, content: content)
        }
        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B>(
            _ prism: Optic::Optic<Source, Source, Focus, Focus>.Prism,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<A, B>,
            Focus == (A, B),
            Content == Map<Pair<A, B>, (A, B), Parts.Failure>.Coder<Parts>
        {
            self.init(prism, .init(prism), absent: absent, content: content)
        }

        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B, C>(
            _ prism: Optic::Optic<Source, Source, Focus, Focus>.Prism,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<Pair<A, B>, C>,
            Focus == (A, B, C),
            Content == Map<Pair<Pair<A, B>, C>, (A, B, C), Parts.Failure>.Coder<Parts>
        {
            self.init(prism, .init(prism), absent: absent, content: content)
        }

        @inlinable
        public init<Buffer: ~Copyable & ~Escapable, Parts: Coding, A, B, C, D>(
            _ prism: Optic::Optic<Source, Source, Focus, Focus>.Prism,
            absent: Parts.Failure,
            @Coder::Coder.Builder<Input, Buffer> content: () -> Parts
        )
        where
            Parts.Input == Input,
            Parts.Buffer == Buffer,
            Parts.Output == Pair<Pair<Pair<A, B>, C>, D>,
            Focus == (A, B, C, D),
            Content == Map<Pair<Pair<Pair<A, B>, C>, D>, (A, B, C, D), Parts.Failure>.Coder<Parts>
        {
            self.init(prism, .init(prism), absent: absent, content: content)
        }
    }
#endif
