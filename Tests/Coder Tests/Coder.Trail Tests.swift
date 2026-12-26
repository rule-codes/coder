import Coder
import Testing

@Suite struct `Coder.Trail Tests` {}

extension `Coder.Trail Tests` {

    enum First {}

    enum Second {}

    static let first = ObjectIdentifier(First.self)

    static let second = ObjectIdentifier(Second.self)

    @Test
    func `a record that does not hold itself has no name`() {
        var trail = Coder.Trail()

        #expect(trail.enter(Self.first, named: "Node") == nil)
        #expect(trail.leave(named: "Node") == nil)
    }

    @Test
    func `a record entered again while open is referred to, and named when it is left`() {
        var trail = Coder.Trail()

        #expect(trail.enter(Self.first, named: "Node") == nil)
        #expect(trail.enter(Self.first, named: "Node") == "Node")
        #expect(trail.leave(named: "Node") == "Node")
        #expect(trail.enter(Self.first, named: "Node") == "Node")
    }

    @Test
    func `of two records that hold each other, both are named`() {
        var trail = Coder.Trail()

        #expect(trail.enter(Self.first, named: "Branch") == nil)
        #expect(trail.enter(Self.second, named: "Leaf") == nil)
        #expect(trail.enter(Self.first, named: "Branch") == "Branch")
        #expect(trail.leave(named: "Leaf") == "Leaf")
        #expect(trail.leave(named: "Branch") == "Branch")
    }

    @Test
    func `leaving a trail on which nothing was entered says nothing`() {
        var trail = Coder.Trail()

        #expect(trail.leave(named: "Node") == nil)
    }

    @Test
    func `two identities with one name are told apart`() {
        var trail = Coder.Trail()

        #expect(trail.name("Node", for: Self.first) == "Node")
        #expect(trail.name("Node", for: Self.second) == "Node_2")
        #expect(trail.name("Node", for: Self.first) == "Node")
        #expect(trail.identity(of: "Node_2") == Self.second)
    }
}
