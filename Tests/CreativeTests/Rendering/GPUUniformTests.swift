import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct GPUUniformTests {
    /// A value whose shader size isn't a multiple of 4.
    struct SixBytes: BitwiseShaderType, Equatable {
        static var shaderLayout: ShaderLayout { ShaderLayout(size: 6, alignment: 2) }
        var bits: UInt64 = 0
    }

    @Test func bufferIsCreatedOnFirstWrite() throws {
        try GPUDevice.withDefault {
            let uniform = GPUUniform(Vector3D(1, 2, 3))
            #expect(uniform.buffer == nil)
            let buffer = uniform.write()
            #expect(uniform.buffer === buffer)
            #expect(buffer.size == 12)
            #expect(buffer.usage == [.uniform, .copyDst])
            #expect(uniform.write() === buffer)
        }
    }

    @Test func sizeRoundsUpToMultipleOf4() throws {
        try GPUDevice.withDefault {
            let uniform = GPUUniform(SixBytes())
            #expect(uniform.write().size == 8)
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

    @Test func assigningEqualValueDoesNotNeedWrite() throws {
        try GPUDevice.withDefault {
            let uniform = GPUUniform(Vector2D(1, 2))
            uniform.write()
            uniform.value = Vector2D(1, 2)
            #expect(!uniform.needsWrite)
        }
    }
}
