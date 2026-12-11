import WebGPU

/// A set of resources that shaders access together as one bind group.
///
/// ```swift
/// struct Tint: BindGroupConvertible {
///     let color = Uniform(Color.red)
///
///     static var bindGroupLayoutEntries: [BindGroupLayoutEntry] {
///         [BindGroupLayoutEntry(binding: 0, visibility: .fragment, buffer: BufferBindingLayout(type: .uniform))]
///     }
///
///     func prepareBindGroupEntries() -> [BindGroupEntry] {
///         [BindGroupEntry(binding: 0, uniform: color)]
///     }
/// }
/// ```
@MainActor
public protocol BindGroupConvertible {
    /// The layout of each binding in the bind group.
    static var bindGroupLayoutEntries: [BindGroupLayoutEntry] { get }

    /// Prepares and returns the resource for each binding in `bindGroupLayoutEntries`.
    ///
    /// This is called before each draw that uses the bind group, so it should be cheap when nothing has changed. The
    /// bind group is rebuilt whenever a returned resource differs from the previous call, so avoid returning new
    /// resources unnecessarily.
    func prepareBindGroupEntries() -> [BindGroupEntry]
}

extension BindGroupEntry {
    /// Creates an entry binding the buffer of `uniform`, after writing its value if it has changed.
    @MainActor
    public init(binding: UInt32, uniform: Uniform<some ShaderEncodable>) {
        self.init(binding: binding, buffer: uniform.write())
    }

    /// Creates an entry binding `texture` for shaders to read.
    @MainActor
    init(binding: UInt32, texture: Texture2D) {
        self.init(binding: binding, textureView: texture.view)
    }
}

extension BindGroupConvertible {
    /// Creates a bind group layout from `bindGroupLayoutEntries`, using the default device.
    static func makeBindGroupLayout() -> BindGroupLayout {
        GraphicsDevice.default.device.createBindGroupLayout(descriptor: BindGroupLayoutDescriptor(
            entries: bindGroupLayoutEntries))
    }

    /// Creates a bind group from the entries returned by `prepareBindGroupEntries()`, using the default device.
    ///
    /// `layout` must have been created by `makeBindGroupLayout()`, or be equivalent to one that was.
    func makeBindGroup(layout: BindGroupLayout) -> BindGroup {
        GraphicsDevice.default.device.createBindGroup(descriptor: BindGroupDescriptor(
            layout: layout,
            entries: prepareBindGroupEntries()))
    }
}
