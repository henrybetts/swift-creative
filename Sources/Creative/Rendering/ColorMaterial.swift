import WebGPU

/// A material that fills meshes with a single color.
@MainActor
public final class ColorMaterial: Material2D {
    /// The fill color.
    public var color: Color {
        get { uniform.value }
        set { uniform.value = newValue }
    }

    /// The uniform holding `color`.
    private let uniform: Uniform<Color>

    /// The shader module for drawing 2D meshes, created on first use.
    private lazy var shaderModule2D = GraphicsDevice.default.device.createShaderModule(descriptor: ShaderModuleDescriptor(
        nextInChain: ShaderSourceWgsl(code: Self.shaderSource2D)))

    /// The layout of the material's bindings, created on first use.
    private lazy var bindGroupLayout = GraphicsDevice.default.device.createBindGroupLayout(descriptor: BindGroupLayoutDescriptor(
        entries: [BindGroupLayoutEntry(binding: 0, visibility: .fragment, buffer: BufferBindingLayout(type: .uniform))]))

    /// Creates a material with the given fill color.
    public init(color: Color = .white) {
        uniform = Uniform(color)
    }

    public func pipelineDescriptor2D(for mesh: RenderMesh) -> RenderPipelineDescriptor2D {
        RenderPipelineDescriptor2D(shaderModule: shaderModule2D, bindGroupLayout: bindGroupLayout)
    }

    public func bindGroupEntries2D() -> [BindGroupEntry] {
        [BindGroupEntry(binding: 0, uniform: uniform)]
    }

    /// The WGSL source for drawing 2D meshes.
    private static let shaderSource2D = """
        struct View {
            viewFromWorld: mat3x3f,
            clipFromView: mat3x3f,
        }

        struct Object {
            worldFromLocal: mat3x3f,
        }

        @group(0) @binding(0) var<uniform> view: View;
        @group(1) @binding(0) var<uniform> color: vec4f;
        @group(2) @binding(0) var<uniform> object: Object;

        @vertex
        fn vertexMain(@location(0) position: vec2f) -> @builtin(position) vec4f {
            let clipPosition = view.clipFromView * view.viewFromWorld * object.worldFromLocal * vec3f(position, 1.0);
            return vec4f(clipPosition.xy, 0.0, clipPosition.z);
        }

        @fragment
        fn fragmentMain() -> @location(0) vec4f {
            return color;
        }
        """
}
