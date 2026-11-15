import WebGPU

/// A value shared with shaders through a uniform buffer.
///
/// Changes to `value` are uploaded to the GPU before the uniform is next used for rendering.
@MainActor
public final class GPUUniform<Value: ShaderEncodable> {
    /// The value to share with shaders.
    public var value: Value {
        didSet { needsWrite = true }
    }

    /// The uniform buffer holding the encoded value.
    let buffer: Buffer

    /// Whether `value` has changed since it was last written to `buffer`.
    private(set) var needsWrite = true

    /// Creates a uniform with an initial value, using the default device.
    ///
    /// The value is uploaded on the first write.
    public init(_ value: Value) {
        self.value = value
        // `writeBuffer` requires sizes that are a multiple of 4.
        let size = (Value.shaderLayout.size + 3) & ~3
        guard let buffer = GPUDevice.default.device.createBuffer(descriptor: BufferDescriptor(
            usage: [.uniform, .copyDst],
            size: UInt64(size)))
        else {
            preconditionFailure("Failed to create a GPU buffer of \(size) bytes")
        }
        self.buffer = buffer
    }

    /// Uploads `value` to the buffer if it has changed since the last write.
    func write() {
        guard needsWrite else { return }
        var encoder = ShaderEncoder()
        encoder.encode(value)
        encoder.advance(by: Int(buffer.size) - encoder.bytes.count)
        encoder.bytes.withUnsafeBytes { GPUDevice.default.device.queue.writeBuffer(buffer, data: $0) }
        needsWrite = false
    }
}
