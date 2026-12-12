import WebGPU

/// A material that fills meshes with a color, optionally multiplied by a texture.
///
/// The texture is sampled at the mesh's texture coordinates, or at its local positions if it has none, transformed
/// by `textureTransform`. Texture coordinates run from (0, 0) at the texture's top-left corner to (1, 1) at its
/// bottom-right, and are clamped to the texture's edges.
@MainActor
public final class ColorMaterial: Material2D {
    /// The values of the material's uniform.
    struct Values: Hashable, ShaderEncodable {
        /// The fill color.
        var color: Color

        /// The transform applied to texture coordinates before sampling.
        var textureTransform: AffineTransform2D

        /// The layout of the WGSL `ColorMaterial` struct: a `vec4f` then a `mat3x2f`, padded to the `vec4f` alignment.
        static var shaderLayout: ShaderLayout {
            ShaderLayout(size: 48, alignment: Color.shaderLayout.alignment)
        }

        func encode(to encoder: inout ShaderEncoder) {
            encoder.encode(color)
            encoder.encode(textureTransform)
        }
    }

    /// The fill color, which `colorTexture` is multiplied by.
    public var color: Color {
        get { uniform.value.color }
        set { uniform.value.color = newValue }
    }

    /// The texture multiplied by `color`, or `nil` to fill with `color` alone.
    public var colorTexture: Texture2D?

    /// The transform applied to the mesh's texture coordinates, or to its local positions if it has none, before
    /// sampling textures.
    public var textureTransform: AffineTransform2D {
        get { uniform.value.textureTransform }
        set { uniform.value.textureTransform = newValue }
    }

    /// The uniform holding `color` and `textureTransform`.
    private let uniform: Uniform<Values>

    /// The shader module for drawing 2D meshes, created on first use.
    private lazy var shaderModule2D = GraphicsDevice.default.device.createShaderModule(descriptor: ShaderModuleDescriptor(
        nextInChain: ShaderSourceWgsl(code: Self.shaderSource2D)))

    /// The layout of the material's bindings, created on first use.
    private lazy var bindGroupLayout = Self.makeBindGroupLayout()

    /// Creates a material with the given fill color and optional texture.
    public init(color: Color = .white, colorTexture: Texture2D? = nil, textureTransform: AffineTransform2D = .identity) {
        uniform = Uniform(Values(color: color, textureTransform: textureTransform))
        self.colorTexture = colorTexture
    }

    public func pipelineDescriptor2D(for mesh: RenderMesh) -> RenderPipelineDescriptor2D {
        if mesh.textureCoordinateBuffer == nil {
            RenderPipelineDescriptor2D(shaderModule: shaderModule2D, bindGroupLayout: bindGroupLayout)
        } else {
            RenderPipelineDescriptor2D(
                shaderModule: shaderModule2D,
                vertexEntryPoint: "vertexMainTextureCoordinates",
                vertexAttributes: [.position, .textureCoordinates],
                bindGroupLayout: bindGroupLayout)
        }
    }

    public func bindGroupEntries2D() -> [BindGroupEntry] {
        prepareBindGroupEntries()
    }

    /// The WGSL source for drawing 2D meshes, with a vertex entry point for meshes with and without texture
    /// coordinates.
    private static let shaderSource2D = """
        struct View {
            viewFromWorld: mat3x3f,
            clipFromView: mat3x3f,
        }

        struct ColorMaterial {
            color: vec4f,
            textureTransform: mat3x2f,
        }

        struct Object {
            worldFromLocal: mat3x3f,
        }

        struct VertexOutput {
            @builtin(position) position: vec4f,
            @location(0) textureCoordinates: vec2f,
        }

        @group(0) @binding(0) var<uniform> view: View;
        @group(1) @binding(0) var<uniform> material: ColorMaterial;
        @group(1) @binding(1) var colorTexture: texture_2d<f32>;
        @group(1) @binding(2) var colorSampler: sampler;
        @group(2) @binding(0) var<uniform> object: Object;

        fn vertexOutput(position: vec2f, textureCoordinates: vec2f) -> VertexOutput {
            let clipPosition = view.clipFromView * view.viewFromWorld * object.worldFromLocal * vec3f(position, 1.0);
            return VertexOutput(
                vec4f(clipPosition.xy, 0.0, clipPosition.z),
                material.textureTransform * vec3f(textureCoordinates, 1.0));
        }

        @vertex
        fn vertexMain(@location(0) position: vec2f) -> VertexOutput {
            return vertexOutput(position, position);
        }

        @vertex
        fn vertexMainTextureCoordinates(
            @location(0) position: vec2f,
            @location(2) textureCoordinates: vec2f,
        ) -> VertexOutput {
            return vertexOutput(position, textureCoordinates);
        }

        @fragment
        fn fragmentMain(input: VertexOutput) -> @location(0) vec4f {
            return material.color * textureSample(colorTexture, colorSampler, input.textureCoordinates);
        }
        """
}

extension ColorMaterial: BindGroupConvertible {
    public static var bindGroupLayoutEntries: [BindGroupLayoutEntry] {
        [
            BindGroupLayoutEntry(binding: 0, visibility: [.vertex, .fragment], buffer: BufferBindingLayout(type: .uniform)),
            BindGroupLayoutEntry(
                binding: 1, visibility: .fragment, texture: TextureBindingLayout(sampleType: .float, viewDimension: .type2d)),
            BindGroupLayoutEntry(binding: 2, visibility: .fragment, sampler: SamplerBindingLayout(type: .filtering)),
        ]
    }

    public func prepareBindGroupEntries() -> [BindGroupEntry] {
        [
            BindGroupEntry(binding: 0, uniform: uniform),
            BindGroupEntry(binding: 1, texture: colorTexture ?? .white),
            BindGroupEntry(binding: 2, sampler: GraphicsDevice.default.linearClampSampler),
        ]
    }
}
