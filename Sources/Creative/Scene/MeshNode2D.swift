import WebGPU

/// A node that draws a mesh with a material.
///
/// The node draws nothing unless both `mesh` and `material` are set.
@MainActor
open class MeshNode2D: Node2D {
    /// The GPU resources for drawing one mesh with one pipeline descriptor.
    private struct PipelineState {
        let mesh: GPUMesh
        let descriptor: RenderPipelineDescriptor2D
        let pipeline: RenderPipeline
        var materialBindGroup: CachedBindGroup
    }

    /// The mesh to draw, in the node's coordinate space.
    public var mesh: GPUMesh?

    /// The material the mesh is drawn with.
    public var material: (any Material2D)?

    /// The pipeline state from the last draw, which is reused while the mesh and descriptor are unchanged.
    private var pipelineState: PipelineState?

    /// The bind group for the node's `ObjectBindings`, created on first draw.
    private var objectBindGroup: CachedBindGroup?

    /// Creates a node that draws `mesh` with `material`.
    public init(
        mesh: GPUMesh? = nil,
        material: (any Material2D)? = nil,
        position: Point2D = .origin,
        rotation: Angle = .zero,
        scale: Size2D = Size2D(1, 1)
    ) {
        self.mesh = mesh
        self.material = material
        super.init(position: position, rotation: rotation, scale: scale)
    }

    /// Creates a node that draws `mesh` with `material`, uploading the mesh to the default device.
    ///
    /// To share a mesh between nodes, create a `GPUMesh` once and pass it instead.
    public convenience init(
        mesh: some Mesh2DConvertible,
        material: (any Material2D)? = nil,
        position: Point2D = .origin,
        rotation: Angle = .zero,
        scale: Size2D = Size2D(1, 1)
    ) {
        self.init(mesh: GPUMesh(mesh), material: material, position: position, rotation: rotation, scale: scale)
    }

    override func draw(with renderPass: RenderPassEncoder, format: TextureFormat, worldFromLocal: AffineTransform2D) {
        guard let mesh, let material else { return }

        var state = pipelineState(for: mesh, descriptor: material.pipelineDescriptor2D(for: mesh), format: format)
        let materialBindGroup = state.materialBindGroup.bindGroup(for: material.bindGroupEntries2D())
        pipelineState = state

        bindings.uniform.value.worldFromLocal = ProjectiveTransform2D(worldFromLocal)
        if objectBindGroup == nil {
            objectBindGroup = CachedBindGroup(layout: ObjectBindings.makeBindGroupLayout())
        }
        let objectBindGroup = objectBindGroup!.bindGroup(for: bindings.prepareBindGroupEntries())

        renderPass.setPipeline(state.pipeline)
        renderPass.setBindGroup(groupIndex: 1, group: materialBindGroup)
        renderPass.setBindGroup(groupIndex: ObjectBindings.groupIndex, group: objectBindGroup)
        for (slot, attribute) in state.descriptor.vertexAttributes.enumerated() {
            renderPass.setVertexBuffer(slot: UInt32(slot), buffer: mesh.buffer(for: attribute))
        }
        if let indexBuffer = mesh.indexBuffer {
            renderPass.setIndexBuffer(indexBuffer, format: .uint32)
            renderPass.drawIndexed(indexCount: UInt32(mesh.count))
        } else {
            renderPass.draw(vertexCount: UInt32(mesh.count))
        }
    }

    /// Returns the current pipeline state if it matches `mesh` and `descriptor`, otherwise a new one.
    private func pipelineState(
        for mesh: GPUMesh,
        descriptor: RenderPipelineDescriptor2D,
        format: TextureFormat
    ) -> PipelineState {
        if let pipelineState, pipelineState.mesh === mesh, pipelineState.descriptor == descriptor {
            return pipelineState
        }
        let materialLayout = descriptor.bindGroupLayout
            ?? GPUDevice.default.device.createBindGroupLayout(descriptor: BindGroupLayoutDescriptor(entries: []))
        return PipelineState(
            mesh: mesh,
            descriptor: descriptor,
            pipeline: descriptor.makeRenderPipeline(for: mesh, format: format, materialLayout: materialLayout),
            materialBindGroup: CachedBindGroup(layout: materialLayout))
    }
}
