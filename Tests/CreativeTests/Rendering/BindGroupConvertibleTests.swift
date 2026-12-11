import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct BindGroupConvertibleTests {
    struct Material: BindGroupConvertible {
        let transform = Uniform(AffineTransform2D.identity)
        let tint = Uniform(Color.red)

        static var bindGroupLayoutEntries: [BindGroupLayoutEntry] {
            [
                BindGroupLayoutEntry(binding: 0, visibility: .vertex, buffer: BufferBindingLayout(type: .uniform)),
                BindGroupLayoutEntry(binding: 1, visibility: .fragment, buffer: BufferBindingLayout(type: .uniform)),
            ]
        }

        func prepareBindGroupEntries() -> [BindGroupEntry] {
            [BindGroupEntry(binding: 0, uniform: transform), BindGroupEntry(binding: 1, uniform: tint)]
        }
    }

    @Test func makeBindGroup() throws {
        try GraphicsDevice.withDefault {
            let error = validationError {
                let material = Material()
                _ = material.makeBindGroup(layout: Material.makeBindGroupLayout())
            }
            #expect(error == nil)
        }
    }

    @Test func uniformEntryWritesValue() throws {
        try GraphicsDevice.withDefault {
            let uniform = Uniform(Vector2D(1, 2))
            _ = BindGroupEntry(binding: 0, uniform: uniform)
            #expect(!uniform.needsWrite)
        }
    }

    @Test func textureEntryUsesView() throws {
        try GraphicsDevice.withDefault {
            let texture = Texture2D(Image(width: 1, height: 1, pixels: [255, 0, 0, 255]))
            #expect(BindGroupEntry(binding: 0, texture: texture).textureView === texture.view)
        }
    }
}
