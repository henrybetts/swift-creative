/// Everything a renderer needs to draw one 2D object.
@MainActor
struct RenderItem2D {
    /// Identifies the object across frames, so the renderer can reuse its GPU resources.
    ///
    /// Must be unique within a frame.
    var id: ObjectIdentifier

    /// The mesh to draw, in the object's local space.
    var mesh: RenderMesh

    /// The material the mesh is drawn with.
    var material: any Material2D

    /// The transform from the object's local space to world space.
    var worldFromLocal: AffineTransform2D
}
