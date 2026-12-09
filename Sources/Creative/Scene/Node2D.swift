import WebGPU

/// A node in a 2D scene graph, positioned relative to its parent.
@MainActor
open class Node2D: Node {
    /// The position of the node's origin in its parent's coordinate space.
    public var position: Point2D

    /// The node's rotation about its origin.
    public var rotation: Angle

    /// The node's scale about its origin.
    public var scale: Size2D

    public private(set) weak var parent: Node2D?

    public private(set) var children: [Node2D] = []

    /// The scene this node is the root of, if any.
    weak var owningScene: Scene2D?

    /// The resources specific to drawing this node.
    let bindings = ObjectBindings()

    /// Creates a node with no parent or children.
    public init(position: Point2D = .origin, rotation: Angle = .zero, scale: Size2D = Size2D(1, 1)) {
        self.position = position
        self.rotation = rotation
        self.scale = scale
    }

    /// The transform from this node's coordinate space to its parent's.
    public var transform: AffineTransform2D {
        AffineTransform2D(scale: scale, rotation: rotation, translation: Vector2D(position))
    }

    /// The transform from this node's coordinate space to the coordinate space at the top of its tree.
    public var worldTransform: AffineTransform2D {
        if let parent {
            parent.worldTransform * transform
        } else {
            transform
        }
    }

    /// The scene this node is in, if any.
    public var scene: Scene2D? {
        var root = self
        while let parent = root.parent {
            root = parent
        }
        return root.owningScene
    }

    /// Encodes the commands that draw this node, but not its children, with `worldFromLocal` as its world transform.
    ///
    /// The scene has already set the `ViewBindings` bind group. Does nothing by default.
    func draw(with renderPass: RenderPassEncoder, format: TextureFormat, worldFromLocal: AffineTransform2D) {}

    public func insertChild(_ child: Node2D, at index: Int) {
        precondition(child.owningScene == nil, "A scene's root node can't be added as a child")
        precondition(child !== self && !isDescendant(of: child), "A node can't be added to itself or its descendants")
        let count = child.parent === self ? children.count - 1 : children.count
        precondition((0...count).contains(index), "Child index out of range")

        child.removeFromParent()
        children.insert(child, at: index)
        child.parent = self
    }

    public func removeFromParent() {
        guard let parent else {
            return
        }
        parent.children.removeAll { $0 === self }
        self.parent = nil
    }
}
