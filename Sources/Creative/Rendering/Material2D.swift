import WebGPU

/// An object that determines how 2D meshes are shaded.
///
/// A material can be shared by many nodes. The requirements are likely to change, so custom materials aren't
/// recommended yet.
@MainActor
public protocol Material2D: AnyObject {
    /// Returns a descriptor of the pipeline that draws `mesh` with this material.
    ///
    /// The pipeline is rebuilt whenever the descriptor changes, so return an equal descriptor, with the same shader
    /// module, when the material's configuration hasn't changed.
    func pipelineDescriptor2D(for mesh: RenderMesh) -> RenderPipelineDescriptor2D

    /// Prepares and returns the resource for each binding in the descriptor's `bindGroupLayout`.
    ///
    /// This is called once per frame that draws the material, so it should be cheap when nothing has changed. The bind group is rebuilt
    /// whenever a returned resource differs from the previous call.
    func bindGroupEntries2D() -> [BindGroupEntry]
}
