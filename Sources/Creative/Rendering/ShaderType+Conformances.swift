// MARK: - Scalars

/// A scalar type that can be used as a component of shader vectors.
public protocol ShaderScalar: BitwiseShaderType {}

extension Float: ShaderScalar {
    /// The layout of `f32`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(size: 4, alignment: 4) }
}

extension Int32: ShaderScalar {
    /// The layout of `i32`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(size: 4, alignment: 4) }
}

extension UInt32: ShaderScalar {
    /// The layout of `u32`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(size: 4, alignment: 4) }
}

// MARK: - Vectors

extension SIMD2: ShaderType, ShaderEncodable where Scalar: ShaderScalar {
    /// The layout of `vec2<T>`.
    public static var shaderLayout: ShaderLayout {
        let scalarSize = Scalar.shaderLayout.size
        return ShaderLayout(size: 2 * scalarSize, alignment: 2 * scalarSize)
    }

    /// Encodes the vector by copying its bytes.
    public func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encodeBytes(of: self)
    }
}

extension SIMD3: ShaderType, ShaderEncodable where Scalar: ShaderScalar {
    /// The layout of `vec3<T>`, which is aligned as if it had four components.
    public static var shaderLayout: ShaderLayout {
        let scalarSize = Scalar.shaderLayout.size
        return ShaderLayout(size: 3 * scalarSize, alignment: 4 * scalarSize)
    }

    /// Encodes the vector by copying its bytes.
    public func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encodeBytes(of: self)
    }
}

extension SIMD4: ShaderType, ShaderEncodable where Scalar: ShaderScalar {
    /// The layout of `vec4<T>`.
    public static var shaderLayout: ShaderLayout {
        let scalarSize = Scalar.shaderLayout.size
        return ShaderLayout(size: 4 * scalarSize, alignment: 4 * scalarSize)
    }

    /// Encodes the vector by copying its bytes.
    public func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encodeBytes(of: self)
    }
}

// MARK: - Matrices

extension ShaderLayout {
    /// The layout of a matrix with the given number of columns, each laid out like `column`.
    fileprivate init(columns: Int, of column: ShaderLayout) {
        self.init(size: columns * column.stride, alignment: column.alignment)
    }
}

extension Matrix2x2: BitwiseShaderType {
    /// The layout of `mat2x2<f32>`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(columns: 2, of: Vector2D.shaderLayout) }
}

extension Matrix3x3: BitwiseShaderType {
    /// The layout of `mat3x3<f32>`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(columns: 3, of: Vector3D.shaderLayout) }
}

extension Matrix4x4: BitwiseShaderType {
    /// The layout of `mat4x4<f32>`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(columns: 4, of: Vector4D.shaderLayout) }
}

extension AffineTransform2D: ShaderEncodable {
    /// The layout of `mat3x2<f32>`, with the translation as the last column.
    public static var shaderLayout: ShaderLayout { ShaderLayout(columns: 3, of: Vector2D.shaderLayout) }

    /// Encodes the linear transform's columns followed by the translation, as Swift doesn't guarantee field order.
    public func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encode(linearTransform)
        encoder.encode(translation)
    }
}

// MARK: - Raw representable types

extension ShaderType where Self: RawRepresentable, RawValue: ShaderType {
    /// The layout of the underlying raw value.
    public static var shaderLayout: ShaderLayout { RawValue.shaderLayout }
}

extension Angle: ShaderEncodable {}
extension Color: ShaderEncodable {}
extension Vector2D: ShaderEncodable {}
extension Vector3D: ShaderEncodable {}
extension Vector4D: ShaderEncodable {}
extension Point2D: ShaderEncodable {}
extension Point3D: ShaderEncodable {}
extension Size2D: ShaderEncodable {}
extension Size3D: ShaderEncodable {}
extension ProjectiveTransform2D: ShaderEncodable {}
