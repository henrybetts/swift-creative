import Testing
@testable import Creative

@MainActor @Suite struct ShapeNode2DTests {
    let size = Size2D(64, 64)

    @Test func fillsShape() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let node = ShapeNode2D(shape: Rectangle2D(x: 0, y: 0, width: 32, height: 32), fillColor: .red)
            scene.rootNode.addChild(node)

            let pixels = renderedPixels(of: scene, size: size)
            // Rows run from the top, so world y = 16 is row 47.
            #expect(pixels[47 * 64 + 16] == SIMD4(255, 0, 0, 255))
            #expect(pixels[16 * 64 + 48] == SIMD4(0, 0, 0, 255))
        }
    }

    @Test func drawsNewShapeAfterChange() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let renderer = Renderer2D()
            let node = ShapeNode2D(shape: Rectangle2D(x: 0, y: 0, width: 32, height: 32), fillColor: .red)
            scene.rootNode.addChild(node)
            #expect(renderedPixels(of: scene, size: size, using: renderer)[16 * 64 + 48] == SIMD4(0, 0, 0, 255))

            node.shape.size = Size2D(64, 64)
            #expect(renderedPixels(of: scene, size: size, using: renderer)[16 * 64 + 48] == SIMD4(255, 0, 0, 255))
        }
    }

    @Test func drawsNewFillColorAfterChange() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let renderer = Renderer2D()
            let node = ShapeNode2D(shape: Rectangle2D(x: 0, y: 0, width: 64, height: 64), fillColor: .red)
            scene.rootNode.addChild(node)
            _ = renderedPixels(of: scene, size: size, using: renderer)

            node.fillColor = .green
            #expect(renderedPixels(of: scene, size: size, using: renderer)[0] == SIMD4(0, 255, 0, 255))
        }
    }
}
