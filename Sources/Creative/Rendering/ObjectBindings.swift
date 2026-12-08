import WebGPU

/// The resources specific to drawing one object, bound to group 2.
///
/// In WGSL:
///
/// ```wgsl
/// struct Object {
///     worldFromLocal: mat3x3f,
/// }
///
/// @group(2) @binding(0) var<uniform> object: Object;
/// ```
@MainActor
struct ObjectBindings: BindGroupConvertible {
    /// The values of the `Object` uniform.
    struct Uniform: Hashable, ShaderEncodable {
        /// The transform from the object's local space to world space.
        var worldFromLocal = ProjectiveTransform2D.identity

        /// The layout of the WGSL `Object` struct.
        static var shaderLayout: ShaderLayout { ProjectiveTransform2D.shaderLayout }

        func encode(to encoder: inout ShaderEncoder) {
            encoder.encode(worldFromLocal)
        }
    }

    /// The index of the bind group in a pipeline layout.
    static let groupIndex: UInt32 = 2

    /// The `Object` uniform.
    let uniform = GPUUniform(Uniform())

    static var bindGroupLayoutEntries: [BindGroupLayoutEntry] {
        [BindGroupLayoutEntry(binding: 0, visibility: [.vertex, .fragment], buffer: BufferBindingLayout(type: .uniform))]
    }

    func prepareBindGroupEntries() -> [BindGroupEntry] {
        [BindGroupEntry(binding: 0, uniform: uniform)]
    }
}
