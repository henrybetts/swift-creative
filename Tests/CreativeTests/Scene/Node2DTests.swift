import Testing
@testable import Creative

@MainActor @Suite struct Node2DTests {
    let parent = Node2D()
    let a = Node2D()
    let b = Node2D()
    let c = Node2D()

    @Test func addChild() {
        parent.addChild(a)
        parent.addChild(b)
        #expect(identities(parent.children) == identities([a, b]))
        #expect(a.parent === parent)
        #expect(parent.parent == nil)
    }

    @Test func insertChild() {
        parent.addChild(a)
        parent.addChild(b)
        parent.insertChild(c, at: 1)
        #expect(identities(parent.children) == identities([a, c, b]))
    }

    @Test func moveWithinParent() {
        parent.addChild(a)
        parent.addChild(b)
        parent.addChild(c)
        parent.addChild(a)
        #expect(identities(parent.children) == identities([b, c, a]))
        parent.insertChild(a, at: 0)
        #expect(identities(parent.children) == identities([a, b, c]))
    }

    @Test func reparent() {
        parent.addChild(a)
        b.addChild(a)
        #expect(parent.children.isEmpty)
        #expect(identities(b.children) == identities([a]))
        #expect(a.parent === b)
    }

    @Test func removeFromParent() {
        parent.addChild(a)
        parent.addChild(b)
        a.removeFromParent()
        #expect(identities(parent.children) == identities([b]))
        #expect(a.parent == nil)
        a.removeFromParent()
        #expect(a.parent == nil)
    }

    @Test func removeAllChildren() {
        parent.addChild(a)
        parent.addChild(b)
        parent.removeAllChildren()
        #expect(parent.children.isEmpty)
        #expect(a.parent == nil)
        #expect(b.parent == nil)
    }

    @Test func isDescendant() {
        parent.addChild(a)
        a.addChild(b)
        #expect(b.isDescendant(of: a))
        #expect(b.isDescendant(of: parent))
        #expect(!b.isDescendant(of: b))
        #expect(!parent.isDescendant(of: b))
        #expect(!c.isDescendant(of: parent))
    }

    @Test func descendants() {
        parent.addChild(a)
        parent.addChild(c)
        a.addChild(b)
        #expect(identities(parent.descendants) == identities([a, b, c]))
        #expect(identities(b.descendants).isEmpty)
    }

    @Test func transform() {
        let node = Node2D(position: Point2D(4, 5), rotation: .quarterTurn, scale: Size2D(2, 3))
        #expect(node.transform == AffineTransform2D(scale: Size2D(2, 3), rotation: .quarterTurn, translation: Vector2D(4, 5)))
        #expect(Node2D().transform == .identity)
    }

    @Test func worldTransform() {
        parent.position = Point2D(10, 0)
        parent.scale = Size2D(2, 2)
        a.position = Point2D(1, 1)
        parent.addChild(a)
        #expect(a.worldTransform == parent.transform * a.transform)
        #expect(a.worldTransform * Point2D.origin == Point2D(12, 2))
        #expect(parent.worldTransform == parent.transform)
    }

    @Test func scene() {
        let scene = Scene2D()
        scene.rootNode.addChild(a)
        a.addChild(b)
        #expect(scene.rootNode.scene === scene)
        #expect(b.scene === scene)
        a.removeFromParent()
        #expect(b.scene == nil)
    }

    @Test func rootNodeRemoveFromParentDoesNothing() {
        let scene = Scene2D()
        scene.rootNode.removeFromParent()
        #expect(scene.rootNode.scene === scene)
    }
}

/// The identities of `nodes`, so sequences of nodes can be compared with `==`.
@MainActor private func identities(_ nodes: some Sequence<Node2D>) -> [ObjectIdentifier] {
    nodes.map(ObjectIdentifier.init)
}
