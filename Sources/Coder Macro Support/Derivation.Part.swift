#if Syntax || Macros
    extension Derivation {
        public struct Part {
            public let index: Int
            public let label: String?
            public let type: String
            public let member: String
            public let absent: String?
            public let value: String
            public let isRead: Bool

            public init(index: Int, label: String?, type: String, member: String, absent: String?, value: String, isRead: Bool = true) {
                self.index = index
                self.label = label
                self.type = type
                self.member = member
                self.absent = absent
                self.value = value
                self.isRead = isRead
            }
        }
    }

    extension Derivation.Part: Swift.Sendable {}
    extension Derivation.Part: Swift.Equatable {}
    extension Derivation.Part: Swift.Hashable {}
#endif
