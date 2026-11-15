/// A type that can encode itself into shader memory.
public protocol ShaderEncodable: ShaderType {
    /// Encodes the value's members into the encoder, in shader layout order.
    ///
    /// Implementations shouldn't call this directly on members. Use `encoder.encode(_:)`, which handles alignment and
    /// padding.
    func encode(to encoder: inout ShaderBufferEncoder)
}

/// A type whose Swift memory representation can be copied directly into shader memory.
///
/// Conforming promises that the first `shaderLayout.size` bytes of the type's Swift representation match its WGSL
/// layout. Swift doesn't guarantee the field order of structs with more than one stored property, so those should
/// encode their members individually instead.
public protocol BitwiseShaderType: ShaderEncodable, BitwiseCopyable {}

extension BitwiseShaderType {
    /// Encodes the value by copying its bytes.
    public func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encodeBytes(of: self)
    }
}

extension ShaderEncodable where Self: RawRepresentable, RawValue: ShaderEncodable {
    /// Encodes the underlying raw value.
    public func encode(to encoder: inout ShaderBufferEncoder) {
        encoder.encode(rawValue)
    }
}

/// Encodes values into bytes following WGSL's layout rules, for uniform and storage buffers.
///
/// Values are aligned and padded automatically. Padding inserted by the encoder is zero, but a bit-copied value keeps
/// any padding inside its Swift representation, such as the unused fourth lane of each `Matrix3x3` column.
public struct ShaderBufferEncoder {
    /// The encoded bytes.
    public private(set) var bytes: [UInt8] = []

    /// Creates an empty encoder.
    public init() {}

    /// Encodes a value at the next offset that satisfies its alignment, padded to its shader size.
    public mutating func encode<T: ShaderEncodable>(_ value: T) {
        let layout = T.shaderLayout
        align(to: layout.alignment)
        let end = bytes.count + layout.size
        value.encode(to: &self)
        precondition(bytes.count <= end, "\(T.self) encoded more bytes than its shader size")
        advance(by: end - bytes.count)
    }

    /// Pads with zeros up to the next multiple of the given power-of-two alignment.
    public mutating func align(to alignment: Int) {
        precondition(alignment > 0 && alignment & (alignment - 1) == 0, "Alignment must be a power of two")
        let aligned = (bytes.count + alignment - 1) & ~(alignment - 1)
        advance(by: aligned - bytes.count)
    }

    /// Pads with the given number of zero bytes.
    public mutating func advance(by count: Int) {
        precondition(count >= 0, "Count must not be negative")
        bytes.append(contentsOf: repeatElement(0, count: count))
    }

    /// Copies the first `shaderLayout.size` bytes of the value's Swift representation.
    ///
    /// Only call this for types whose Swift representation matches their shader layout.
    mutating func encodeBytes<T: ShaderType>(of value: T) {
        let size = T.shaderLayout.size
        precondition(MemoryLayout<T>.size >= size, "\(T.self) is smaller in Swift than its shader size")
        withUnsafeBytes(of: value) { bytes.append(contentsOf: $0.prefix(size)) }
    }
}
