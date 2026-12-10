import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct ObjectBindingsTests {
    @Test func uniformEncodesWorldFromLocal() {
        let uniform = ObjectBindings.Values(worldFromLocal: ProjectiveTransform2D(translation: Vector2D(1, 2)))
        var encoder = ShaderEncoder()
        encoder.encode(uniform)
        var expected = ShaderEncoder()
        expected.encode(uniform.worldFromLocal)
        #expect(ObjectBindings.Values.shaderLayout == ShaderLayout(size: 48, alignment: 16))
        #expect(encoder.bytes == expected.bytes)
    }

    @Test func layout() {
        #expect(ObjectBindings.groupIndex == 2)
        let entries = ObjectBindings.bindGroupLayoutEntries
        #expect(entries.count == 1)
        #expect(entries[0].visibility == [.vertex, .fragment])
        #expect(entries[0].buffer.type == .uniform)
    }

    @Test func makeBindGroup() throws {
        try GraphicsDevice.withDefault {
            let error = validationError {
                _ = ObjectBindings().makeBindGroup(layout: ObjectBindings.makeBindGroupLayout())
            }
            #expect(error == nil)
        }
    }
}
