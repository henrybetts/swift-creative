/// A 2D scene.
@MainActor
public final class Scene2D {
    /// The color the scene is cleared to before it's drawn.
    public var backgroundColor = Color.black

    /// The node at the top of the scene graph. Add nodes to the scene as its descendants.
    public let rootNode = Node2D()

    /// Creates an empty scene.
    public init() {
        rootNode.owningScene = self
    }

    /// Returns the items that draw the scene's nodes, parent first, then each child in order.
    func renderItems() -> [RenderItem2D] {
        var items: [RenderItem2D] = []
        appendRenderItems(of: rootNode, worldFromParent: .identity, to: &items)
        return items
    }

    /// Appends the items that draw `node` and its descendants, where `worldFromParent` is the world transform of the
    /// node's parent.
    private func appendRenderItems(of node: Node2D, worldFromParent: AffineTransform2D, to items: inout [RenderItem2D]) {
        let worldFromLocal = worldFromParent * node.transform
        if let item = node.renderItem(worldFromLocal: worldFromLocal) {
            items.append(item)
        }
        for child in node.children {
            appendRenderItems(of: child, worldFromParent: worldFromLocal, to: &items)
        }
    }

    /// Returns the view uniform that maps `0...size` in world space to clip space, with the origin at the bottom left
    /// and y pointing up.
    ///
    /// The view is centred on `size / 2`, as if seen by a camera there, and the projection scales it to clip space.
    func viewUniform(size: Size2D) -> ViewBindings.Uniform {
        ViewBindings.Uniform(
            viewFromWorld: ProjectiveTransform2D(translation: Vector2D(-size.width / 2, -size.height / 2)),
            clipFromView: ProjectiveTransform2D(scale: Size2D(2, 2) / size))
    }
}
