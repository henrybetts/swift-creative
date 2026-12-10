import WebGPU

/// Draws lists of 2D render items, keeping their GPU resources between frames.
///
/// Resources, including pipelines, are released after a frame that doesn't use them.
@MainActor
final class Renderer2D {
    /// Identifies a pipeline by everything it's built from.
    private struct PipelineKey: Hashable {
        let descriptor: RenderPipelineDescriptor2D
        let topology: PrimitiveTopology
        let isIndexed: Bool
        let format: TextureFormat
    }

    /// A pipeline, and the frame it was last used in.
    private struct PipelineState {
        let pipeline: RenderPipeline
        var frame: Int
    }

    /// Identifies a material's bind group by the material and the layout it's created with.
    private struct MaterialKey: Hashable {
        let material: ObjectIdentifier
        let layout: ObjectIdentifier
    }

    /// The bind group of a material, which retains the material so its identifier isn't reused.
    private struct MaterialState {
        let material: any Material2D
        var cache: CachedBindGroup
        var bindGroup: BindGroup
        var frame: Int
    }

    /// The resources specific to drawing one object.
    @MainActor
    private struct ObjectState {
        let bindings = ObjectBindings()
        var cache: CachedBindGroup
        var frame: Int
    }

    /// The number of frames rendered, used to find resources that weren't drawn in the latest frame.
    private var frame = 0

    /// The resources shared by every draw in a frame.
    private let viewBindings = ViewBindings()

    /// The bind group for `viewBindings`.
    private lazy var viewBindGroup = CachedBindGroup(layout: ViewBindings.makeBindGroupLayout())

    /// The layout of each object's bind group.
    private lazy var objectLayout = ObjectBindings.makeBindGroupLayout()

    /// The group 1 layout for materials without bindings.
    private lazy var emptyLayout = GraphicsDevice.default.device.createBindGroupLayout(
        descriptor: BindGroupLayoutDescriptor(entries: []))

    /// The pipelines used in the current or previous frame.
    private var pipelines: [PipelineKey: PipelineState] = [:]

    /// The materials drawn in the current or previous frame.
    private var materials: [MaterialKey: MaterialState] = [:]

    /// The objects drawn in the current or previous frame, by `RenderItem2D.id`.
    private var objects: [ObjectIdentifier: ObjectState] = [:]

    /// Encodes and submits the commands that clear `target`, a texture of `format`, to `clearColor`, then draw `items`
    /// in order.
    func render(
        _ items: [RenderItem2D],
        view: ViewBindings.Values,
        clearColor: Color,
        to target: TextureView,
        format: TextureFormat
    ) {
        frame += 1

        let device = GraphicsDevice.default.device
        let encoder = device.createCommandEncoder()
        let renderPass = encoder.beginRenderPass(descriptor: RenderPassDescriptor(colorAttachments: [
            RenderPassColorAttachment(
                view: target,
                loadOp: .clear,
                storeOp: .store,
                clearValue: WebGPU.Color(clearColor))
        ]))

        viewBindings.uniform.value = view
        renderPass.setBindGroup(
            groupIndex: ViewBindings.groupIndex,
            group: viewBindGroup.bindGroup(for: viewBindings.prepareBindGroupEntries()))
        for item in items {
            draw(item, with: renderPass, format: format)
        }

        renderPass.end()
        device.queue.submit(commands: [encoder.finish()])

        pipelines = pipelines.filter { $0.value.frame == frame }
        materials = materials.filter { $0.value.frame == frame }
        objects = objects.filter { $0.value.frame == frame }
    }

    /// Encodes the commands that draw `item` to a target of `format`.
    private func draw(_ item: RenderItem2D, with renderPass: RenderPassEncoder, format: TextureFormat) {
        let mesh = item.mesh
        let descriptor = item.material.pipelineDescriptor2D(for: mesh)
        for attribute in descriptor.vertexAttributes {
            precondition(mesh.buffer(for: attribute) != nil, "The material uses vertex \(attribute)s, but the mesh has none")
        }
        let materialLayout = descriptor.bindGroupLayout ?? emptyLayout

        renderPass.setPipeline(pipeline(for: descriptor, mesh: mesh, format: format, materialLayout: materialLayout))
        renderPass.setBindGroup(groupIndex: 1, group: materialBindGroup(for: item.material, layout: materialLayout))
        renderPass.setBindGroup(groupIndex: ObjectBindings.groupIndex, group: objectBindGroup(for: item))
        for (slot, attribute) in descriptor.vertexAttributes.enumerated() {
            renderPass.setVertexBuffer(slot: UInt32(slot), buffer: mesh.buffer(for: attribute))
        }
        if let indexBuffer = mesh.indexBuffer {
            renderPass.setIndexBuffer(indexBuffer, format: .uint32)
            renderPass.drawIndexed(indexCount: UInt32(mesh.count))
        } else {
            renderPass.draw(vertexCount: UInt32(mesh.count))
        }
    }

    /// Returns the pipeline that draws `mesh` with `descriptor` to a target of `format`, building it if needed.
    private func pipeline(
        for descriptor: RenderPipelineDescriptor2D,
        mesh: RenderMesh,
        format: TextureFormat,
        materialLayout: BindGroupLayout
    ) -> RenderPipeline {
        let key = PipelineKey(descriptor: descriptor, topology: mesh.topology, isIndexed: mesh.indexBuffer != nil, format: format)
        let pipeline = pipelines[key]?.pipeline
            ?? descriptor.makeRenderPipeline(for: mesh, format: format, materialLayout: materialLayout)
        pipelines[key] = PipelineState(pipeline: pipeline, frame: frame)
        return pipeline
    }

    /// Returns the bind group for `material`'s bindings, preparing them only once per frame.
    private func materialBindGroup(for material: any Material2D, layout: BindGroupLayout) -> BindGroup {
        let key = MaterialKey(material: ObjectIdentifier(material), layout: ObjectIdentifier(layout))
        if let state = materials[key], state.frame == frame {
            return state.bindGroup
        }
        var cache = materials[key]?.cache ?? CachedBindGroup(layout: layout)
        let bindGroup = cache.bindGroup(for: material.bindGroupEntries2D())
        materials[key] = MaterialState(material: material, cache: cache, bindGroup: bindGroup, frame: frame)
        return bindGroup
    }

    /// Returns the bind group for `item`'s object bindings, after writing its world transform.
    private func objectBindGroup(for item: RenderItem2D) -> BindGroup {
        precondition(objects[item.id]?.frame != frame, "Render item IDs must be unique within a frame")
        var state = objects[item.id] ?? ObjectState(cache: CachedBindGroup(layout: objectLayout), frame: frame)
        state.frame = frame
        state.bindings.uniform.value.worldFromLocal = ProjectiveTransform2D(item.worldFromLocal)
        let bindGroup = state.cache.bindGroup(for: state.bindings.prepareBindGroupEntries())
        objects[item.id] = state
        return bindGroup
    }
}
