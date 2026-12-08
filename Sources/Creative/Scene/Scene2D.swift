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

    /// Creates an empty scene.
    public init() {
        rootNode.owningScene = self
    }

    /// Encodes and submits the commands that draw the scene to `view`.
    ///
    /// The visible area of world space spans `0...size`, with the origin at the bottom left and y pointing up.
    func draw(to view: TextureView, size: Size2D) {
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
        renderPass.end()
        device.queue.submit(commands: [encoder.finish()])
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
