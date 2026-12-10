import WebGPU

/// A vertex attribute of a 2D mesh, at a fixed shader location.
public enum VertexAttribute2D: Hashable, Sendable {
    /// The vertex position, as `@location(0) vec2f`.
    case position
    /// The vertex color, as `@location(1) vec4f`.
    case color
    /// The vertex texture coordinates, as `@location(2) vec2f`.
    case textureCoordinates

    /// The location of the attribute in a vertex shader.
    var shaderLocation: UInt32 {
        switch self {
        case .position: 0
        case .color: 1
        case .textureCoordinates: 2
        }
    }

    /// The format of the attribute in its vertex buffer.
    var format: VertexFormat {
        switch self {
        case .position, .textureCoordinates: .float32x2
        case .color: .float32x4
        }
    }

    /// The size of the attribute in bytes.
    var stride: UInt64 {
        switch self {
        case .position, .textureCoordinates: 8
        case .color: 16
        }
    }
}

/// How a material draws 2D meshes, which the renderer combines with the mesh and render target to build a pipeline.
///
/// The shader must declare the `View` uniform at group 0, the material's bindings at group 1, and the `Object` uniform
/// at group 2. Shader modules and bind group layouts are compared by identity.
public struct RenderPipelineDescriptor2D: Hashable {
    /// The module containing the vertex and fragment shaders.
    public var shaderModule: ShaderModule

    /// The name of the vertex shader function.
    public var vertexEntryPoint: String

    /// The name of the fragment shader function.
    public var fragmentEntryPoint: String

    /// The mesh attributes passed to the vertex shader, each at its fixed shader location.
    public var vertexAttributes: [VertexAttribute2D]

    /// The layout of the material's bindings at group 1, or `nil` if it has none.
    public var bindGroupLayout: BindGroupLayout?

    /// How fragments are blended with the render target, or `nil` to replace it.
    public var blend: BlendState?

    /// Creates a pipeline descriptor, blending with straight alpha by default.
    public init(
        shaderModule: ShaderModule,
        vertexEntryPoint: String = "vertexMain",
        fragmentEntryPoint: String = "fragmentMain",
        vertexAttributes: [VertexAttribute2D] = [.position],
        bindGroupLayout: BindGroupLayout? = nil,
        blend: BlendState? = .straightAlpha
    ) {
        self.shaderModule = shaderModule
        self.vertexEntryPoint = vertexEntryPoint
        self.fragmentEntryPoint = fragmentEntryPoint
        self.vertexAttributes = vertexAttributes
        self.bindGroupLayout = bindGroupLayout
        self.blend = blend
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.shaderModule === rhs.shaderModule
            && lhs.vertexEntryPoint == rhs.vertexEntryPoint
            && lhs.fragmentEntryPoint == rhs.fragmentEntryPoint
            && lhs.vertexAttributes == rhs.vertexAttributes
            && lhs.bindGroupLayout === rhs.bindGroupLayout
            && lhs.blend == rhs.blend
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(shaderModule))
        hasher.combine(vertexEntryPoint)
        hasher.combine(fragmentEntryPoint)
        hasher.combine(vertexAttributes)
        hasher.combine(bindGroupLayout.map(ObjectIdentifier.init))
        hasher.combine(blend != nil)
        blend?.hash(into: &hasher)
    }
}

// TODO: Replace these with `Hashable` conformances in swift-webgpu, so `BlendState?` can be compared directly.

private extension BlendComponent {
    static func == (lhs: BlendComponent, rhs: BlendComponent) -> Bool {
        lhs.operation == rhs.operation && lhs.srcFactor == rhs.srcFactor && lhs.dstFactor == rhs.dstFactor
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(operation)
        hasher.combine(srcFactor)
        hasher.combine(dstFactor)
    }
}

private extension BlendState {
    static func == (lhs: BlendState, rhs: BlendState) -> Bool {
        lhs.color == rhs.color && lhs.alpha == rhs.alpha
    }

    func hash(into hasher: inout Hasher) {
        color.hash(into: &hasher)
        alpha.hash(into: &hasher)
    }
}

/// Whether two optional blend states are equal.
private func == (lhs: BlendState?, rhs: BlendState?) -> Bool {
    switch (lhs, rhs) {
    case (nil, nil): true
    case let (lhs?, rhs?): lhs == rhs
    default: false
    }
}

extension BlendState {
    /// Blends colors with straight (non-premultiplied) alpha, drawing the source over the destination.
    public static var straightAlpha: BlendState {
        BlendState(
            color: BlendComponent(operation: .add, srcFactor: .srcAlpha, dstFactor: .oneMinusSrcAlpha),
            alpha: BlendComponent(operation: .add, srcFactor: .one, dstFactor: .oneMinusSrcAlpha))
    }
}

extension RenderPipelineDescriptor2D {
    /// Creates a pipeline that draws `mesh` to a target of `format`, using the default device.
    ///
    /// `materialLayout` is the layout of group 1, which is `bindGroupLayout` or an empty layout if that's `nil`.
    @MainActor
    func makeRenderPipeline(for mesh: RenderMesh, format: TextureFormat, materialLayout: BindGroupLayout) -> RenderPipeline {
        for attribute in vertexAttributes {
            precondition(mesh.buffer(for: attribute) != nil, "The material uses vertex \(attribute)s, but the mesh has none")
        }

        let device = GraphicsDevice.default.device
        let layout = device.createPipelineLayout(descriptor: PipelineLayoutDescriptor(bindGroupLayouts: [
            ViewBindings.makeBindGroupLayout(),
            materialLayout,
            ObjectBindings.makeBindGroupLayout(),
        ]))
        let buffers = vertexAttributes.map { attribute in
            VertexBufferLayout(
                stepMode: .vertex,
                arrayStride: attribute.stride,
                attributes: [VertexAttribute(format: attribute.format, offset: 0, shaderLocation: attribute.shaderLocation)])
        }
        let isStrip = mesh.topology == .lineStrip || mesh.topology == .triangleStrip
        return device.createRenderPipeline(descriptor: RenderPipelineDescriptor(
            layout: layout,
            vertex: VertexState(module: shaderModule, entryPoint: vertexEntryPoint, buffers: buffers),
            primitive: PrimitiveState(
                topology: mesh.topology,
                stripIndexFormat: isStrip && mesh.indexBuffer != nil ? .uint32 : .undefined),
            fragment: FragmentState(
                module: shaderModule,
                entryPoint: fragmentEntryPoint,
                targets: [ColorTargetState(format: format, blend: blend)])))
    }
}

extension RenderMesh {
    /// The vertex buffer holding `attribute`, or `nil` if the mesh doesn't have it.
    func buffer(for attribute: VertexAttribute2D) -> Buffer? {
        switch attribute {
        case .position: positionBuffer
        case .color: colorBuffer
        case .textureCoordinates: textureCoordinateBuffer
        }
    }
}
