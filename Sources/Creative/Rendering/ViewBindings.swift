import WebGPU

/// The resources shared by every draw in a view of the world, bound to group 0.
///
/// In WGSL:
///
/// ```wgsl
/// struct View {
///     viewFromWorld: mat3x3f,
///     clipFromView: mat3x3f,
/// }
///
/// @group(0) @binding(0) var<uniform> view: View;
/// ```
@MainActor
struct ViewBindings: BindGroupConvertible {
    /// The values of the `View` uniform.
    struct Uniform: Hashable, ShaderEncodable {
        /// The transform from world space to view space.
        var viewFromWorld = ProjectiveTransform2D.identity

        /// The transform from view space to clip space.
        var clipFromView = ProjectiveTransform2D.identity

        /// The layout of the WGSL `View` struct.
        static var shaderLayout: ShaderLayout {
            ShaderLayout(size: 2 * ProjectiveTransform2D.shaderLayout.size,
                         alignment: ProjectiveTransform2D.shaderLayout.alignment)
        }

        func encode(to encoder: inout ShaderEncoder) {
            encoder.encode(viewFromWorld)
            encoder.encode(clipFromView)
        }
    }

    /// The index of the bind group in a pipeline layout.
    static let groupIndex: UInt32 = 0

    /// The `View` uniform.
    let uniform = GPUUniform(Uniform())

    static var bindGroupLayoutEntries: [BindGroupLayoutEntry] {
        [BindGroupLayoutEntry(binding: 0, visibility: [.vertex, .fragment], buffer: BufferBindingLayout(type: .uniform))]
    }

    func prepareBindGroupEntries() -> [BindGroupEntry] {
        [BindGroupEntry(binding: 0, uniform: uniform)]
    }
}
