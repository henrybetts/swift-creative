import Testing
@testable import Creative

@MainActor @Suite struct ShapeNode2DTests {
    let size = Size2D(64, 64)
    let red: [UInt8] = [255, 0, 0, 255]
    let green: [UInt8] = [0, 255, 0, 255]
    let blue: [UInt8] = [0, 0, 255, 255]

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

    @Test func stretchesFillTexture() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let node = ShapeNode2D(shape: Rectangle2D(x: 0, y: 0, width: 64, height: 64), fillTexture: quadrantTexture())
            scene.rootNode.addChild(node)

            let rendered = renderedPixels(of: scene, size: size)
            #expect(rendered[16 * 64 + 16] == SIMD4(255, 0, 0, 255))
            #expect(rendered[16 * 64 + 48] == SIMD4(0, 255, 0, 255))
            #expect(rendered[48 * 64 + 16] == SIMD4(0, 0, 255, 255))
            #expect(rendered[48 * 64 + 48] == SIMD4(255, 255, 255, 255))
        }
    }

    @Test func multipliesFillTextureByFillColor() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let node = ShapeNode2D(
                shape: Rectangle2D(x: 0, y: 0, width: 64, height: 64),
                fillColor: Color(red: 1, green: 0, blue: 1),
                fillTexture: Texture2D(Image(width: 1, height: 1, pixels: [255, 255, 0, 255])))
            scene.rootNode.addChild(node)
            #expect(renderedPixels(of: scene, size: size)[0] == SIMD4(255, 0, 0, 255))
        }
    }

    @Test func coversWithFillTextureAfterChange() throws {
        try GraphicsDevice.withDefault {
            // 8×1 pixels: red, red, four green, blue, blue. Covering a square shows only the middle green pixels.
            let pixels = Array([red, red, green, green, green, green, blue, blue].joined())
            let scene = Scene2D()
            let renderer = Renderer2D()
            let node = ShapeNode2D(shape: Rectangle2D(x: 0, y: 0, width: 64, height: 64))
            scene.rootNode.addChild(node)
            _ = renderedPixels(of: scene, size: size, using: renderer)

            node.fillTexture = Texture2D(Image(width: 8, height: 1, pixels: pixels))
            node.fillTextureFit = .cover
            let rendered = renderedPixels(of: scene, size: size, using: renderer)
            #expect(rendered[32 * 64] == SIMD4(0, 255, 0, 255))
            #expect(rendered[32 * 64 + 63] == SIMD4(0, 255, 0, 255))
        }
    }

    @Test func updatesFillTextureAfterShapeChange() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let renderer = Renderer2D()
            let node = ShapeNode2D(shape: Rectangle2D(x: 0, y: 0, width: 32, height: 32), fillTexture: quadrantTexture())
            scene.rootNode.addChild(node)
            _ = renderedPixels(of: scene, size: size, using: renderer)

            node.shape.size = Size2D(64, 64)
            #expect(renderedPixels(of: scene, size: size, using: renderer)[16 * 64 + 16] == SIMD4(255, 0, 0, 255))
        }
    }

    @Test func stretchTextureFitUsesBounds() {
        let bounds = Rectangle2D(x: 10, y: 20, width: 40, height: 20)
        #expect(TextureFit.stretch.rectangle(fitting: Size2D(1, 1), to: bounds) == bounds)
    }

    @Test func coverTextureFitKeepsAspectRatio() {
        let bounds = Rectangle2D(x: 10, y: 20, width: 40, height: 20)
        // A square texture covering a 2:1 rectangle extends beyond its top and bottom.
        #expect(TextureFit.cover.rectangle(fitting: Size2D(8, 8), to: bounds) == Rectangle2D(x: 10, y: 10, width: 40, height: 40))
        // A 4:1 texture extends beyond its sides.
        #expect(TextureFit.cover.rectangle(fitting: Size2D(8, 2), to: bounds) == Rectangle2D(x: -10, y: 20, width: 80, height: 20))
    }
}

private typealias TextureFit = ShapeNode2D<Rectangle2D>.TextureFit
