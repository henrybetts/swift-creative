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
