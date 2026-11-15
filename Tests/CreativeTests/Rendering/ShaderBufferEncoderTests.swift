import Testing
@testable import Creative

@Suite struct ShaderBufferEncoderTests {
    @Test func encodesScalars() {
        #expect(encode(Float(1)) == bytes(Float(1)))
        #expect(encode(Int32(-2)) == bytes(Int32(-2)))
        #expect(encode(UInt32(3)) == bytes(UInt32(3)))
    }

    @Test func encodesVec3WithoutTrailingPadding() {
        let value = Vec3AndFloat(vector: SIMD3(1, 2, 3), scalar: 4)
        #expect(encode(value) == bytes(Float(1), Float(2), Float(3), Float(4)))
    }

    @Test func padsMembersToTheirAlignment() {
        let value = FloatAndVec4(scalar: 1, vector: SIMD4(2, 3, 4, 5))
        #expect(encode(value) == bytes(Float(1), Float(0), Float(0), Float(0), Float(2), Float(3), Float(4), Float(5)))
    }

    @Test func padsValuesToTheirShaderSize() {
        let value = Vec4AndFloat(vector: SIMD4(1, 2, 3, 4), scalar: 5)
        #expect(encode(value).count == 32)
    }

    @Test func matrixBitCopyMatchesColumnEncoding() {
        let matrix = Matrix3x3(Vector3D(1, 2, 3), Vector3D(4, 5, 6), Vector3D(7, 8, 9))
        var encoder = ShaderBufferEncoder()
        encoder.encode(matrix.columns.0)
        encoder.encode(matrix.columns.1)
        encoder.encode(matrix.columns.2)
        encoder.align(to: 16)
        #expect(encode(matrix) == encoder.bytes)
    }

    @Test func encodesAffineTransformAsMat3x2() {
        let transform = AffineTransform2D(linearTransform: Matrix2x2(Vector2D(1, 2), Vector2D(3, 4)),
                                          translation: Vector2D(5, 6))
        #expect(encode(transform) == bytes(Float(1), Float(2), Float(3), Float(4), Float(5), Float(6)))
    }

    @Test func encodesRawRepresentableAsRawValue() {
        #expect(encode(Color(rawValue: SIMD4(0.1, 0.2, 0.3, 0.4))) == encode(SIMD4<Float>(0.1, 0.2, 0.3, 0.4)))
        #expect(encode(Angle(radians: 1)) == encode(Float(1)))
    }

    @Test func alignAndAdvancePadWithZeros() {
        var encoder = ShaderBufferEncoder()
        encoder.encode(UInt32(1))
        encoder.align(to: 8)
        #expect(encoder.bytes.count == 8)
        encoder.advance(by: 3)
        #expect(encoder.bytes.count == 11)
        #expect(encoder.bytes[4...].allSatisfy { $0 == 0 })
    }

    // MARK: - Helpers

    private func encode<T: ShaderEncodable>(_ value: T) -> [UInt8] {
        var encoder = ShaderBufferEncoder()
        encoder.encode(value)
        return encoder.bytes
    }

    private func bytes<each T>(_ values: repeat each T) -> [UInt8] {
        var result: [UInt8] = []
        for value in repeat each values {
            withUnsafeBytes(of: value) { result.append(contentsOf: $0) }
        }
        return result
    }
}

/// A `vec3<f32>` followed by an `f32`, which WGSL packs into the vector's trailing padding.
private struct Vec3AndFloat: ShaderEncodable {
    var vector: SIMD3<Float>
    var scalar: Float

    static var shaderLayout: ShaderLayout { ShaderLayout(size: 16, alignment: 16) }

    func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encode(vector)
        encoder.encode(scalar)
    }
}

/// An `f32` followed by a `vec4<f32>`, which must start at the next 16 byte boundary.
private struct FloatAndVec4: ShaderEncodable {
    var scalar: Float
    var vector: SIMD4<Float>

    static var shaderLayout: ShaderLayout { ShaderLayout(size: 32, alignment: 16) }

    func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encode(scalar)
        encoder.encode(vector)
    }
}

/// A `vec4<f32>` followed by an `f32`, whose size WGSL rounds up to its 16 byte alignment.
private struct Vec4AndFloat: ShaderEncodable {
    var vector: SIMD4<Float>
    var scalar: Float

    static var shaderLayout: ShaderLayout { ShaderLayout(size: 32, alignment: 16) }

    func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encode(vector)
        encoder.encode(scalar)
    }
}
