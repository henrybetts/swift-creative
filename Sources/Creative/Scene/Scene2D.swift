import WebGPU

/// A 2D scene.
@MainActor
public final class Scene2D {
    /// The color the scene is cleared to before it's drawn.
    public var backgroundColor = Color.black

    /// The node at the top of the scene graph. Add nodes to the scene as its descendants.
    public let rootNode = Node2D()

    /// The resources shared by every draw in the scene.
    let bindings = ViewBindings()

    /// The bind group for `bindings`, created on first draw.
    private var viewBindGroup: CachedBindGroup?

    /// Creates an empty scene.
    public init() {
        rootNode.owningScene = self
    }

    /// Encodes and submits the commands that draw the scene to `view`, a texture of `format`.
    ///
    /// The visible area of world space spans `0...size`, with the origin at the bottom left and y pointing up. Nodes are
    /// drawn parent first, then each child in order.
    func draw(to view: TextureView, size: Size2D, format: TextureFormat) {
        updateBindings(size: size)

        let device = GPUDevice.default.device
        let encoder = device.createCommandEncoder()
        let renderPass = encoder.beginRenderPass(descriptor: RenderPassDescriptor(colorAttachments: [
            RenderPassColorAttachment(
                view: view,
                loadOp: .clear,
                storeOp: .store,
                clearValue: WebGPU.Color(backgroundColor))
        ]))

        if viewBindGroup == nil {
            viewBindGroup = CachedBindGroup(layout: ViewBindings.makeBindGroupLayout())
        }
        renderPass.setBindGroup(
            groupIndex: ViewBindings.groupIndex,
            group: viewBindGroup!.bindGroup(for: bindings.prepareBindGroupEntries()))
        draw(rootNode, with: renderPass, format: format, worldFromParent: .identity)

        renderPass.end()
        device.queue.submit(commands: [encoder.finish()])
    }

    /// Draws `node` and its descendants, where `worldFromParent` is the world transform of the node's parent.
    private func draw(
        _ node: Node2D,
        with renderPass: RenderPassEncoder,
        format: TextureFormat,
        worldFromParent: AffineTransform2D
    ) {
        let worldFromLocal = worldFromParent * node.transform
        node.draw(with: renderPass, format: format, worldFromLocal: worldFromLocal)
        for child in node.children {
            draw(child, with: renderPass, format: format, worldFromParent: worldFromLocal)
        }
    }

    /// Updates the bindings so `0...size` in world space fills clip space.
    ///
    /// The view is centred on `size / 2`, as if seen by a camera there, and the projection scales it to clip space.
    func updateBindings(size: Size2D) {
        bindings.uniform.value = ViewBindings.Uniform(
            viewFromWorld: ProjectiveTransform2D(translation: Vector2D(-size.width / 2, -size.height / 2)),
            clipFromView: ProjectiveTransform2D(scale: Size2D(2, 2) / size))
    }
}
