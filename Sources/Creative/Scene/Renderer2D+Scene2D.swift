import WebGPU

extension Renderer2D {
    /// Encodes and submits the commands that draw `scene` to `target`, a texture of `format`.
    ///
    /// The visible area of world space spans `0...size`.
    func render(_ scene: Scene2D, size: Size2D, to target: TextureView, format: TextureFormat) {
        render(
            scene.renderItems(),
            view: scene.viewUniform(size: size),
            clearColor: scene.backgroundColor,
            to: target,
            format: format)
    }
}
