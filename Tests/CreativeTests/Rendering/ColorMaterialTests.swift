import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct ColorMaterialTests {
    @Test func descriptorIsStable() throws {
        try GraphicsDevice.withDefault {
            let material = ColorMaterial(color: .red)
            let mesh = RenderMesh(Rectangle2D(x: 0, y: 0, width: 1, height: 1))
            let descriptor = material.pipelineDescriptor2D(for: mesh)
            #expect(material.pipelineDescriptor2D(for: mesh) == descriptor)
            #expect(material.pipelineDescriptor2D(for: mesh).shaderModule === descriptor.shaderModule)
            #expect(descriptor.vertexAttributes == [.position])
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

    @Test func makeRenderPipeline() throws {
        try GraphicsDevice.withDefault {
            let material = ColorMaterial()
            let mesh = RenderMesh(Rectangle2D(x: 0, y: 0, width: 1, height: 1))
            let descriptor = material.pipelineDescriptor2D(for: mesh)
            let error = validationError {
                _ = descriptor.makeRenderPipeline(
                    for: mesh, format: .bgra8UnormSrgb, materialLayout: descriptor.bindGroupLayout!)
            }
            #expect(error == nil)
        }
    }
}
