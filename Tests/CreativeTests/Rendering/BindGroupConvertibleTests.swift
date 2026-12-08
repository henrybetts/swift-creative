import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct BindGroupConvertibleTests {
    struct Material: BindGroupConvertible {
        let transform = GPUUniform(AffineTransform2D.identity)
        let tint = GPUUniform(Color.red)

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
        try GPUDevice.withDefault {
            let error = validationError {
                let material = Material()
                _ = material.makeBindGroup(layout: Material.makeBindGroupLayout())
            }
            #expect(error == nil)
        }
    }

    @Test func uniformEntryWritesValue() throws {
        try GPUDevice.withDefault {
            let uniform = GPUUniform(Vector2D(1, 2))
            _ = BindGroupEntry(binding: 0, uniform: uniform)
            #expect(!uniform.needsWrite)
        }
    }
}
