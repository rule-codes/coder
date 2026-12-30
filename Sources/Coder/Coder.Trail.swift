extension Coder {

    public struct Trail {
        @usableFromInline internal var open: [(identity: ObjectIdentifier, outer: Swift::Set<ObjectIdentifier>)] = []
        @usableFromInline internal var names: [ObjectIdentifier: Swift::String] = [:]
        @usableFromInline internal var taken: Swift::Set<Swift::String> = []
        @usableFromInline internal var named: Swift::Set<ObjectIdentifier> = []
        @usableFromInline internal var referred: Swift::Set<ObjectIdentifier> = []

        @inlinable
        public init() {}
    }
}

extension Coder.Trail {

    @inlinable
    public mutating func enter(_ identity: ObjectIdentifier, named name: Swift::String) -> Swift::String? {
        if open.contains(where: { $0.identity == identity }) {
            referred.insert(identity)
            return self.name(name, for: identity)
        }
        if named.contains(identity) { return self.name(name, for: identity) }
        open.append((identity, referred))
        referred = []
        return nil
    }

    @inlinable
    public mutating func leave(named name: Swift::String) -> Swift::String? {
        guard let (identity, outer) = open.popLast() else { return nil }
        let isCircular = !referred.isEmpty
        referred.remove(identity)
        referred.formUnion(outer)
        guard isCircular else { return nil }
        named.insert(identity)
        return self.name(name, for: identity)
    }

    @inlinable
    public mutating func name(_ name: Swift::String, for identity: ObjectIdentifier) -> Swift::String {
        if let known = names[identity] { return known }
        var candidate = name
        var number = 1
        while !taken.insert(candidate).inserted {
            number += 1
            candidate = "\(name)_\(number)"
        }
        names[identity] = candidate
        return candidate
    }

    @inlinable
    public func identity(of name: Swift::String) -> ObjectIdentifier? {
        names.first { $0.value == name }?.key
    }
}

extension Coder.Trail: Swift.Sendable {}
