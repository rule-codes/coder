#if Pair && Skip
    import Coder
    import Either
    import Testing

    @Suite struct `Coder.Builder.Failure Tests` {
        enum One: Swift.Error, Equatable { case one }
        enum Two: Swift.Error, Equatable { case two }

        private typealias Block = Coder.Builder<Substring, Substring>

        private static func value<Failure: Swift.Error>(_ failure: Failure?) -> Coder.Witness<Substring, Int, Substring, Failure> {
            Coder.Witness(
                parse: { _ throws(Failure) in
                    if let failure { throw failure }
                    return 1
                },
                serialize: { _, _ throws(Failure) in
                    if let failure { throw failure }
                }
            )
        }

        private static func unit<Failure: Swift.Error>(_ failure: Failure?) -> Coder.Witness<Substring, Void, Substring, Failure> {
            Coder.Witness(
                parse: { _ throws(Failure) in
                    if let failure { throw failure }
                },
                serialize: { _, _ throws(Failure) in
                    if let failure { throw failure }
                }
            )
        }

        private static func failure<C: Coding>(of coder: C) -> C.Failure? where C.Input == Substring {
            var input: Substring = ""
            do throws(C.Failure) {
                _ = try coder.parse(&input)
                return nil
            } catch {
                return error
            }
        }

        @Test func `two values fail with the failure that can occur, or with the side it came from`() {
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(Never?.none), next: Self.value(Two.two))) == .two)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(One.one), next: Self.value(Never?.none))) == .one)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(Never?.none), next: Self.value(Never?.none))) == nil)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(One.one), next: Self.value(Two.two))) == .left(.one))
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(One?.none), next: Self.value(Two.two))) == .right(.two))
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(One?.none), next: Self.value(One.one))) == .one)
        }

        @Test func `a value and a marker fail with the failure that can occur, or with the side it came from`() {
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(Never?.none), next: Self.unit(Two.two))) == .two)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(One.one), next: Self.unit(Never?.none))) == .one)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(Never?.none), next: Self.unit(Never?.none))) == nil)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(One.one), next: Self.unit(Two.two))) == .left(.one))
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(One?.none), next: Self.unit(Two.two))) == .right(.two))
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.value(One?.none), next: Self.unit(One.one))) == .one)
        }

        @Test func `a marker and a value fail with the failure that can occur, or with the side it came from`() {
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(Never?.none), next: Self.value(Two.two))) == .two)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(One.one), next: Self.value(Never?.none))) == .one)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(Never?.none), next: Self.value(Never?.none))) == nil)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(One.one), next: Self.value(Two.two))) == .left(.one))
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(One?.none), next: Self.value(Two.two))) == .right(.two))
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(One?.none), next: Self.value(One.one))) == .one)
        }

        @Test func `two markers fail with the failure that can occur, or with the side it came from`() {
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(Never?.none), next: Self.unit(Two.two))) == .two)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(One.one), next: Self.unit(Never?.none))) == .one)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(Never?.none), next: Self.unit(Never?.none))) == nil)
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(One.one), next: Self.unit(Two.two))) == .left(.one))
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(One?.none), next: Self.unit(Two.two))) == .right(.two))
            #expect(Self.failure(of: Block.buildPartialBlock(accumulated: Self.unit(One?.none), next: Self.unit(One.one))) == .one)
        }

        @Test func `a pair of coders fails with the failure that can occur, or with the side it came from`() {
            #expect(Self.failure(of: Pair(Self.value(Never?.none), Self.value(Two.two)).coder()) == .two)
            #expect(Self.failure(of: Pair(Self.value(One.one), Self.value(Never?.none)).coder()) == .one)
            #expect(Self.failure(of: Pair(Self.value(Never?.none), Self.value(Never?.none)).coder()) == nil)
            #expect(Self.failure(of: Pair(Self.value(One?.none), Self.value(Two.two)).coder()) == .right(.two))
            #expect(Self.failure(of: Pair(Self.value(One?.none), Self.value(One.one)).coder()) == .one)
        }
    }
#endif
