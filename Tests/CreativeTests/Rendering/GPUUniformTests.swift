import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct GPUUniformTests {
    /// A value whose shader size isn't a multiple of 4.
    struct SixBytes: BitwiseShaderType {
        static var shaderLayout: ShaderLayout { ShaderLayout(size: 6, alignment: 2) }
        var bits: UInt64 = 0
    }

    @Test func buffer() throws {
        try GPUDevice.withDefault {
            let uniform = GPUUniform(Vector3D(1, 2, 3))
            #expect(uniform.buffer.size == 12)
            #expect(uniform.buffer.usage == [.uniform, .copyDst])
        }
    }

    @Test func sizeRoundsUpToMultipleOf4() throws {
        try GPUDevice.withDefault {
            let uniform = GPUUniform(SixBytes())
            #expect(uniform.buffer.size == 8)
            uniform.write()
        }
    }

    @Test func writeOnlyWhenChanged() throws {
        try GPUDevice.withDefault {
            let uniform = GPUUniform(Vector2D(1, 2))
            #expect(uniform.needsWrite)
            uniform.write()
            #expect(!uniform.needsWrite)
            uniform.value.x = 3
            #expect(uniform.needsWrite)
            uniform.write()
            #expect(!uniform.needsWrite)
        }
    }
}
