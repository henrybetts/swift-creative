/// A node that draws a mesh with a material.
@MainActor
open class MeshNode2D: Node2D {
    /// The mesh to draw, in the node's coordinate space.
    public var mesh: RenderMesh

    /// The material the mesh is drawn with.
    public var material: any Material2D

    /// Creates a node that draws `mesh` with `material`.
    public init(
        mesh: RenderMesh,
        material: any Material2D,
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
    /// To share a mesh between nodes, create a `RenderMesh` once and pass it instead.
    public convenience init(
        mesh: some Mesh2DConvertible,
        material: any Material2D,
        position: Point2D = .origin,
        rotation: Angle = .zero,
        scale: Size2D = Size2D(1, 1)
    ) {
        self.init(mesh: RenderMesh(mesh), material: material, position: position, rotation: rotation, scale: scale)
    }

    override func renderItem(worldFromLocal: AffineTransform2D) -> RenderItem2D {
        RenderItem2D(id: ObjectIdentifier(self), mesh: mesh, material: material, worldFromLocal: worldFromLocal)
    }
}
