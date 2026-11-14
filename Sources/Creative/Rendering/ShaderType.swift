/// A type that can be shared with shaders through uniform and storage buffers.
///
/// The layout describes the type's WGSL host-shareable representation, which may differ from its Swift
/// `MemoryLayout`.
public protocol ShaderType {
    /// The layout of the type in shader memory.
    static var shaderLayout: ShaderLayout { get }
}

/// The size and alignment of a type in shader memory, following WGSL's layout rules.
public struct ShaderLayout: Hashable, Sendable {
    /// The number of bytes the type occupies, excluding trailing padding.
    public var size: Int

    /// The required byte alignment of the type.
    public var alignment: Int

    /// The number of bytes between consecutive elements of an array of the type.
    public var stride: Int

    /// Creates a layout with the given size and power-of-two alignment.
    public init(size: Int, alignment: Int) {
        precondition(size > 0, "Size must be positive")
        precondition(alignment > 0 && alignment & (alignment - 1) == 0, "Alignment must be a power of two")
        self.size = size
        self.alignment = alignment
        self.stride = (size + alignment - 1) / alignment * alignment
    }
}

// MARK: - Scalars

/// A scalar type that can be used as a component of shader vectors.
public protocol ShaderScalar: ShaderType {}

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

extension SIMD2: ShaderType where Scalar: ShaderScalar {
    /// The layout of `vec2<T>`.
    public static var shaderLayout: ShaderLayout {
        let scalarSize = Scalar.shaderLayout.size
        return ShaderLayout(size: 2 * scalarSize, alignment: 2 * scalarSize)
    }
}

extension SIMD3: ShaderType where Scalar: ShaderScalar {
    /// The layout of `vec3<T>`, which is aligned as if it had four components.
    public static var shaderLayout: ShaderLayout {
        let scalarSize = Scalar.shaderLayout.size
        return ShaderLayout(size: 3 * scalarSize, alignment: 4 * scalarSize)
    }
}

extension SIMD4: ShaderType where Scalar: ShaderScalar {
    /// The layout of `vec4<T>`.
    public static var shaderLayout: ShaderLayout {
        let scalarSize = Scalar.shaderLayout.size
        return ShaderLayout(size: 4 * scalarSize, alignment: 4 * scalarSize)
    }
}

// MARK: - Matrices

extension ShaderLayout {
    /// The layout of a matrix with the given number of columns, each laid out like `column`.
    fileprivate init(columns: Int, of column: ShaderLayout) {
        self.init(size: columns * column.stride, alignment: column.alignment)
    }
}

extension Matrix2x2: ShaderType {
    /// The layout of `mat2x2<f32>`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(columns: 2, of: Vector2D.shaderLayout) }
}

extension Matrix3x3: ShaderType {
    /// The layout of `mat3x3<f32>`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(columns: 3, of: Vector3D.shaderLayout) }
}

extension Matrix4x4: ShaderType {
    /// The layout of `mat4x4<f32>`.
    public static var shaderLayout: ShaderLayout { ShaderLayout(columns: 4, of: Vector4D.shaderLayout) }
}

extension AffineTransform2D: ShaderType {
    /// The layout of `mat3x2<f32>`, with the translation as the last column.
    public static var shaderLayout: ShaderLayout { ShaderLayout(columns: 3, of: Vector2D.shaderLayout) }
}

// MARK: - Raw representable types

extension ShaderType where Self: RawRepresentable, RawValue: ShaderType {
    /// The layout of the underlying raw value.
    public static var shaderLayout: ShaderLayout { RawValue.shaderLayout }
}

extension Angle: ShaderType {}
extension Color: ShaderType {}
extension Vector2D: ShaderType {}
extension Vector3D: ShaderType {}
extension Vector4D: ShaderType {}
extension Point2D: ShaderType {}
extension Point3D: ShaderType {}
extension Size2D: ShaderType {}
extension Size3D: ShaderType {}
extension ProjectiveTransform2D: ShaderType {}
