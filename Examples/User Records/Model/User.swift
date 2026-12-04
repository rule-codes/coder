@_exported public import Coder

public struct User: Equatable, Sendable {
    public let name: String
    public let age: UInt8
    public init(name: String, age: UInt8) {
        self.name = name
        self.age = age
    }
}

extension User {
    public enum Failure: Swift.Error, Equatable {
        case rejected
        case invalidAge(String)
        case invalidName
        case trailingInput
        case repetition
    }
}

#if Pair && Skip && Map
    extension User {
        public struct Coder: Coding {
            public init() {}
            @Coder::Builder<Substring, String>
            public var body:
                some Coding & Parsing<Substring, User, User.Failure>
                    & Serializing<User, String, User.Failure>
            {
                Coder::Coder(
                    { (fields: consuming Pair<String, String>) throws(User.Failure) -> User in
                        guard let age = UInt8(fields.second), (0...130).contains(age) else {
                            throw .invalidAge(fields.second)
                        }
                        return User(name: fields.first, age: age)
                    },
                    from: { (user: borrowing User) throws(User.Failure) -> Pair<String, String> in
                        guard (0...130).contains(user.age) else {
                            throw .invalidAge(String(user.age))
                        }
                        guard !user.name.isEmpty, user.name.allSatisfy({ $0.isLetter || $0 == " " })
                        else {
                            throw .invalidName
                        }
                        return Pair(user.name, String(user.age))
                    }
                ) {
                    text { $0.isLetter || $0 == " " }
                    literal(",")
                    text { $0 >= "0" && $0 <= "9" }
                    literal("\n")
                }
            }

            public func whole(_ input: Substring) throws(User.Failure) -> User {
                try parse(input, or: .trailingInput)
            }
        }
    }

    private func literal(_ text: String) -> Coder<Substring, Void, String, User.Failure> {
        Coder(
            parse: { input throws(User.Failure) in
                guard input.hasPrefix(text) else { throw .rejected }
                input.removeFirst(text.count)
            },
            serialize: { _, buffer throws(User.Failure) in buffer.append(contentsOf: text) }
        )
    }

    private func text(
        while accepts: @escaping (Character) -> Bool
    ) -> Coder<
        Substring, String, String, User.Failure
    > {
        Coder(
            parse: { input throws(User.Failure) in
                let token = input.prefix(while: accepts)
                guard !token.isEmpty else { throw .rejected }
                input.removeFirst(token.count)
                return String(token)
            },
            serialize: { output, buffer throws(User.Failure) in
                guard !output.isEmpty, output.allSatisfy(accepts) else { throw .rejected }
                buffer.append(contentsOf: output)
            }
        )
    }

    #if Repetition
        extension User {
            public struct Records: Coding {
                public init() {}
                public var body:
                    some Coding & Parsing<Substring, [User], User.Failure>
                        & Serializing<[User], String, User.Failure>
                {
                    return Repetition((0...), operation: User.Coder()).coder(
                        rejected: { $0 == .rejected },
                        failure: { _ in .repetition }
                    )
                }
            }
        }
        public func records(_ input: inout Substring) throws(User.Failure) -> [User] {
            try User.Records().parse(&input)
        }

        @available(*, deprecated, renamed: "User.Records")
        public typealias UserRecords = User.Records
    #endif
#endif

@available(*, deprecated, renamed: "User.Failure")
public typealias RecordFailure = User.Failure
