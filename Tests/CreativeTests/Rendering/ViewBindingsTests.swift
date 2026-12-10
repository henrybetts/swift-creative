import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct ViewBindingsTests {
    @Test func uniformEncodesViewFromWorldThenClipFromView() {
        let uniform = ViewBindings.Values(viewFromWorld: ProjectiveTransform2D(translation: Vector2D(1, 2)),
                                            clipFromView: ProjectiveTransform2D(scale: Size2D(3, 4)))
        let bytes = encode(uniform)
        #expect(ViewBindings.Values.shaderLayout == ShaderLayout(size: 96, alignment: 16))
        #expect(bytes.count == 96)
        #expect(Array(bytes[..<48]) == encode(uniform.viewFromWorld))
        #expect(Array(bytes[48...]) == encode(uniform.clipFromView))
    }

    @Test func layout() {
        #expect(ViewBindings.groupIndex == 0)
        let entries = ViewBindings.bindGroupLayoutEntries
        #expect(entries.count == 1)
        #expect(entries[0].visibility == [.vertex, .fragment])
        #expect(entries[0].buffer.type == .uniform)
    }

    @Test func makeBindGroup() throws {
        try GraphicsDevice.withDefault {
            let error = validationError {
                _ = ViewBindings().makeBindGroup(layout: ViewBindings.makeBindGroupLayout())
            }
            #expect(error == nil)
        }
    }

    private func encode<T: ShaderEncodable>(_ value: T) -> [UInt8] {
        var encoder = ShaderEncoder()
        encoder.encode(value)
        return encoder.bytes
    }
}
