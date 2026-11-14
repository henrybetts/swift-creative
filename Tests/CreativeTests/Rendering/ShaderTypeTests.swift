import Testing
@testable import Creative

@Suite struct ShaderTypeTests {
    @Test func strideRoundsSizeUpToAlignment() {
        #expect(ShaderLayout(size: 12, alignment: 16).stride == 16)
        #expect(ShaderLayout(size: 16, alignment: 16).stride == 16)
        #expect(ShaderLayout(size: 4, alignment: 4).stride == 4)
    }

    @Test func scalarLayouts() {
        #expect(Float.shaderLayout == ShaderLayout(size: 4, alignment: 4))
        #expect(Int32.shaderLayout == ShaderLayout(size: 4, alignment: 4))
        #expect(UInt32.shaderLayout == ShaderLayout(size: 4, alignment: 4))
    }

    @Test func vectorLayouts() {
        #expect(SIMD2<Float>.shaderLayout == ShaderLayout(size: 8, alignment: 8))
        #expect(SIMD3<Float>.shaderLayout == ShaderLayout(size: 12, alignment: 16))
        #expect(SIMD4<Float>.shaderLayout == ShaderLayout(size: 16, alignment: 16))
        #expect(SIMD3<Int32>.shaderLayout == ShaderLayout(size: 12, alignment: 16))
    }

    @Test func matrixLayouts() {
        #expect(Matrix2x2.shaderLayout == ShaderLayout(size: 16, alignment: 8))
        #expect(Matrix3x3.shaderLayout == ShaderLayout(size: 48, alignment: 16))
        #expect(Matrix4x4.shaderLayout == ShaderLayout(size: 64, alignment: 16))
        #expect(AffineTransform2D.shaderLayout == ShaderLayout(size: 24, alignment: 8))
    }

    @Test func rawRepresentableUsesRawValueLayout() {
        #expect(Angle.shaderLayout == Float.shaderLayout)
        #expect(Color.shaderLayout == SIMD4<Float>.shaderLayout)
        #expect(Vector3D.shaderLayout == SIMD3<Float>.shaderLayout)
        #expect(ProjectiveTransform2D.shaderLayout == Matrix3x3.shaderLayout)
    }

    /// The built-in conformances are laid out like their Swift representations, ready for a direct byte copy.
    @Test func builtInLayoutsMatchSwiftMemoryLayout() {
        let types: [any ShaderType.Type] = [
            Float.self, Int32.self, UInt32.self,
            SIMD2<Float>.self, SIMD3<Float>.self, SIMD4<Float>.self,
            SIMD2<Int32>.self, SIMD3<Int32>.self, SIMD4<Int32>.self,
            SIMD2<UInt32>.self, SIMD3<UInt32>.self, SIMD4<UInt32>.self,
            Matrix2x2.self, Matrix3x3.self, Matrix4x4.self, AffineTransform2D.self,
            Angle.self, Color.self, Vector2D.self, Vector3D.self, Vector4D.self,
            Point2D.self, Point3D.self, Size2D.self, Size3D.self, ProjectiveTransform2D.self,
        ]
        for type in types {
            expectMatchesSwiftLayout(type)
        }
    }

    /// Checks that the shader layout of `type` is compatible with its Swift memory layout.
    private func expectMatchesSwiftLayout<T: ShaderType>(_ type: T.Type) {
        let layout = T.shaderLayout
        #expect(layout.alignment == MemoryLayout<T>.alignment, "\(T.self) alignment")
        #expect(layout.stride == MemoryLayout<T>.stride, "\(T.self) stride")
        #expect(layout.size <= MemoryLayout<T>.size, "\(T.self) size")
    }
}
