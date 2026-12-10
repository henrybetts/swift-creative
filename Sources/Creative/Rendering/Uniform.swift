import WebGPU

/// A value shared with shaders through a uniform buffer.
///
/// The buffer is created on the first write, and changes to `value` are uploaded before the uniform is next used for
/// rendering. Assigning an equal value doesn't cause an upload.
@MainActor
public final class Uniform<Value: ShaderEncodable & Equatable> {
    /// The value to share with shaders.
    public var value: Value {
        didSet {
            if value != oldValue {
                needsWrite = true
            }
        }
    }

    /// The uniform buffer holding the encoded value, or `nil` before the first write.
    private(set) var buffer: Buffer?

    /// Whether `value` has changed since it was last written to `buffer`.
    private(set) var needsWrite = true

    /// Creates a uniform with an initial value.
    ///
    /// The buffer is created and the value uploaded on the first write.
    public init(_ value: Value) {
        self.value = value
    }

    /// Uploads `value` if it has changed since the last write, creating the buffer first if needed, using the default
    /// device.
    ///
    /// - Returns: The buffer holding the encoded value.
    @discardableResult
    func write() -> Buffer {
        let buffer = self.buffer ?? makeBuffer()
        guard needsWrite else { return buffer }
        var encoder = ShaderEncoder()
        encoder.encode(value)
        encoder.advance(by: Int(buffer.size) - encoder.bytes.count)
        encoder.bytes.withUnsafeBytes { GraphicsDevice.default.device.queue.writeBuffer(buffer, data: $0) }
        needsWrite = false
        return buffer
    }

    /// Creates and stores a buffer large enough for `Value`.
    private func makeBuffer() -> Buffer {
        // `writeBuffer` requires sizes that are a multiple of 4.
        let size = (Value.shaderLayout.size + 3) & ~3
        guard let buffer = GraphicsDevice.default.device.createBuffer(descriptor: BufferDescriptor(
            usage: [.uniform, .copyDst],
            size: UInt64(size)))
        else {
            preconditionFailure("Failed to create a GPU buffer of \(size) bytes")
        }
        self.buffer = buffer
        return buffer
    }
}
