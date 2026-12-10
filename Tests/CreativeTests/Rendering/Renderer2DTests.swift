import Testing
@testable import Creative

@MainActor @Suite struct Renderer2DTests {
    let size = Size2D(64, 64)

    @Test func drawsChangedTransformOnLaterFrames() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let renderer = Renderer2D()
            let node = MeshNode2D(mesh: Rectangle2D(x: 0, y: 0, width: 32, height: 64), material: ColorMaterial(color: .red))
            scene.rootNode.addChild(node)

            #expect(renderedPixels(of: scene, size: size, using: renderer)[16] == SIMD4(255, 0, 0, 255))
            node.position = Point2D(32, 0)
            let pixels = renderedPixels(of: scene, size: size, using: renderer)
            #expect(pixels[16] == SIMD4(0, 0, 0, 255))
            #expect(pixels[48] == SIMD4(255, 0, 0, 255))
        }
    }

    @Test func drawsSharedMaterialForEachItem() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let mesh = RenderMesh(Rectangle2D(x: 0, y: 0, width: 16, height: 64))
            let material = ColorMaterial(color: .blue)
            scene.rootNode.addChild(MeshNode2D(mesh: mesh, material: material))
            scene.rootNode.addChild(MeshNode2D(mesh: mesh, material: material, position: Point2D(48, 0)))

            let pixels = renderedPixels(of: scene, size: size)
            #expect(pixels[8] == SIMD4(0, 0, 255, 255))
            #expect(pixels[32] == SIMD4(0, 0, 0, 255))
            #expect(pixels[56] == SIMD4(0, 0, 255, 255))
        }
    }
}
