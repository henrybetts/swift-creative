/// A node that fills a shape with a color.
///
/// The node builds and uploads the shape's mesh, rebuilding it the next time it's drawn after `shape` changes.
@MainActor
open class ShapeNode2D<Shape: Polygon2DConvertible>: Node2D {
    /// The shape to draw, in the node's coordinate space.
    public var shape: Shape {
        didSet { renderMesh = nil }
    }

    /// The color the shape is filled with.
    public var fillColor: Color {
        get { material.color }
        set { material.color = newValue }
    }

    /// The material that fills the shape.
    private let material: ColorMaterial

    /// The uploaded mesh of `shape`, or `nil` if it needs rebuilding.
    private var renderMesh: RenderMesh?

    /// Creates a node that fills `shape` with `fillColor`.
    public init(
        shape: Shape,
        fillColor: Color = .white,
        position: Point2D = .origin,
        rotation: Angle = .zero,
        scale: Size2D = Size2D(1, 1)
    ) {
        self.shape = shape
        material = ColorMaterial(color: fillColor)
        super.init(position: position, rotation: rotation, scale: scale)
    }

    override func renderItem(worldFromLocal: AffineTransform2D) -> RenderItem2D? {
        let mesh = renderMesh ?? RenderMesh(shape)
        renderMesh = mesh
        return RenderItem2D(id: ObjectIdentifier(self), mesh: mesh, material: material, worldFromLocal: worldFromLocal)
    }
}
