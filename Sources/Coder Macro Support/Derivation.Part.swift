#if Syntax || Macros
    import Product_Macro

    extension Derivation {
        @Memberwise
        public struct Part {
            public let index: Int
            public let label: String?
            public let type: String
            public let member: String
            public let absent: String?
            public let value: String
            @Default(true) public let isRead: Bool
        }
    }

    extension Derivation.Part: Swift.Sendable {}
    extension Derivation.Part: Swift.Equatable {}
    extension Derivation.Part: Swift.Hashable {}
#endif
