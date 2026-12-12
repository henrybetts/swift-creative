import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct ColorMaterialTests {
    /// A 64×64 square with texture coordinates, (0, 0) at its top-left corner.
    let texturedSquare = Mesh2D(
        positions: [Point2D(0, 0), Point2D(64, 0), Point2D(64, 64), Point2D(0, 64)],
        textureCoordinates: [Point2D(0, 1), Point2D(1, 1), Point2D(1, 0), Point2D(0, 0)],
        indices: [0, 1, 2, 0, 2, 3])

    @Test func descriptorIsStable() throws {
        try GraphicsDevice.withDefault {
            let material = ColorMaterial(color: .red)
            let mesh = RenderMesh(Rectangle2D(x: 0, y: 0, width: 1, height: 1))
            let descriptor = material.pipelineDescriptor2D(for: mesh)
            material.colorTexture = quadrantTexture()
            #expect(material.pipelineDescriptor2D(for: mesh) == descriptor)
            #expect(material.pipelineDescriptor2D(for: mesh).shaderModule === descriptor.shaderModule)
            #expect(descriptor.vertexAttributes == [.position])
        }
    }

    @Test func descriptorUsesTextureCoordinates() throws {
        try GraphicsDevice.withDefault {
            let descriptor = ColorMaterial().pipelineDescriptor2D(for: RenderMesh(texturedSquare))
            #expect(descriptor.vertexEntryPoint == "vertexMainTextureCoordinates")
            #expect(descriptor.vertexAttributes == [.position, .textureCoordinates])
        }
    }

    @Test func colorIsWrittenToUniform() throws {
        try GraphicsDevice.withDefault {
            let material = ColorMaterial(color: .red)
            let buffer = material.bindGroupEntries2D()[0].buffer
            material.color = .blue
            #expect(material.color == .blue)
            #expect(material.bindGroupEntries2D()[0].buffer === buffer)
        }
    }

    @Test func bindsWhiteTextureWithoutColorTexture() throws {
        try GraphicsDevice.withDefault {
            let material = ColorMaterial()
            #expect(material.bindGroupEntries2D()[1].textureView === Texture2D.white.view)

            let texture = quadrantTexture()
            material.colorTexture = texture
            #expect(material.bindGroupEntries2D()[1].textureView === texture.view)
        }
    }

    @Test(arguments: [false, true])
    func makeRenderPipeline(hasTextureCoordinates: Bool) throws {
        try GraphicsDevice.withDefault {
            let material = ColorMaterial()
            let mesh = RenderMesh(hasTextureCoordinates ? texturedSquare : Rectangle2D(x: 0, y: 0, width: 1, height: 1).mesh)
            let descriptor = material.pipelineDescriptor2D(for: mesh)
            let error = validationError {
                _ = descriptor.makeRenderPipeline(
                    for: mesh, format: .bgra8UnormSrgb, materialLayout: descriptor.bindGroupLayout!)
            }
            #expect(error == nil)
        }
    }

    @Test func samplesAtTransformedTextureCoordinates() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let renderer = Renderer2D()
            let material = ColorMaterial(colorTexture: quadrantTexture())
            scene.rootNode.addChild(MeshNode2D(mesh: RenderMesh(texturedSquare), material: material))
            let size = Size2D(64, 64)

            let pixels = renderedPixels(of: scene, size: size, using: renderer)
            #expect(pixels[16 * 64 + 16] == SIMD4(255, 0, 0, 255))
            #expect(pixels[16 * 64 + 48] == SIMD4(0, 255, 0, 255))
            #expect(pixels[48 * 64 + 16] == SIMD4(0, 0, 255, 255))
            #expect(pixels[40 * 64 + 40] == SIMD4(255, 255, 255, 255))

            // Halving the texture coordinates stretches the red top-left quadrant over most of the square.
            material.textureTransform = AffineTransform2D(scale: Size2D(0.5, 0.5))
            #expect(renderedPixels(of: scene, size: size, using: renderer)[40 * 64 + 40] == SIMD4(255, 0, 0, 255))
        }
    }
}
