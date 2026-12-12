/// A node that fills a shape with a color, optionally multiplied by a texture.
///
/// The node builds and uploads the shape's mesh, rebuilding it the next time it's drawn after `shape` changes.
@MainActor
open class ShapeNode2D<Shape: Polygon2DConvertible>: Node2D {
    /// How a texture is scaled to fill a shape's bounds.
    public enum TextureFit: Hashable, Sendable {
        /// Scales the texture to match the bounds exactly, changing its aspect ratio if needed.
        case stretch

        /// Scales the texture uniformly to cover the bounds, centered, cropping whatever extends beyond them.
        case cover
    }

    /// The shape to draw, in the node's coordinate space.
    public var shape: Shape {
        didSet {
            renderMesh = nil
            needsTextureTransformUpdate = true
        }
    }

    /// The color the shape is filled with, multiplied by `fillTexture` if there is one.
    public var fillColor: Color {
        get { material.color }
        set { material.color = newValue }
    }

    /// The texture the shape is filled with, or `nil` to fill with `fillColor` alone.
    ///
    /// The texture is fitted to the shape's bounds according to `fillTextureFit`, and moves with the node.
    public var fillTexture: Texture2D? {
        get { material.colorTexture }
        set {
            material.colorTexture = newValue
            needsTextureTransformUpdate = true
        }
    }

    /// How `fillTexture` is scaled to the shape's bounds.
    public var fillTextureFit: TextureFit {
        didSet { needsTextureTransformUpdate = true }
    }

    /// The material that fills the shape.
    private let material: ColorMaterial

    /// The uploaded mesh of `shape` and its bounding rectangle, or `nil` if it needs rebuilding.
    private var renderMesh: (mesh: RenderMesh, boundingRectangle: Rectangle2D)?

    /// Whether the material's texture transform is out of date with the shape, texture or fit.
    private var needsTextureTransformUpdate = true

    /// Creates a node that fills `shape` with `fillColor`, multiplied by `fillTexture` if there is one.
    public init(
        shape: Shape,
        fillColor: Color = .white,
        fillTexture: Texture2D? = nil,
        fillTextureFit: TextureFit = .stretch,
        position: Point2D = .origin,
        rotation: Angle = .zero,
        scale: Size2D = Size2D(1, 1)
    ) {
        self.shape = shape
        self.fillTextureFit = fillTextureFit
        material = ColorMaterial(color: fillColor, colorTexture: fillTexture)
        super.init(position: position, rotation: rotation, scale: scale)
    }

    override func renderItem(worldFromLocal: AffineTransform2D) -> RenderItem2D? {
        let renderMesh = self.renderMesh ?? {
            let mesh = shape.mesh
            return (RenderMesh(mesh), mesh.boundingRectangle)
        }()
        self.renderMesh = renderMesh
        if needsTextureTransformUpdate, let fillTexture {
            let textureSize = Size2D(Float(fillTexture.width), Float(fillTexture.height))
            let rectangle = fillTextureFit.rectangle(fitting: textureSize, to: renderMesh.boundingRectangle)
            material.textureTransform = Self.textureTransform(mapping: rectangle)
            needsTextureTransformUpdate = false
        }
        return RenderItem2D(
            id: ObjectIdentifier(self), mesh: renderMesh.mesh, material: material, worldFromLocal: worldFromLocal)
    }

    /// Returns the transform that maps local positions in `rectangle` to texture coordinates, with its top-left corner at
    /// (0, 0) and its bottom-right corner at (1, 1).
    private static func textureTransform(mapping rectangle: Rectangle2D) -> AffineTransform2D {
        let rectangle = rectangle.standardized
        let scale = Size2D(1 / rectangle.width, -1 / rectangle.height)
        return AffineTransform2D(
            linearTransform: Matrix2x2(diagonal: Vector2D(rawValue: scale.rawValue)),
            translation: Vector2D(-rectangle.minX * scale.width, rectangle.maxY / rectangle.height))
    }
}

extension ShapeNode2D.TextureFit {
    /// Returns the rectangle that a texture of `size` covers when fitted to `bounds`.
    func rectangle(fitting size: Size2D, to bounds: Rectangle2D) -> Rectangle2D {
        switch self {
        case .stretch:
            return bounds
        case .cover:
            let scale = max(abs(bounds.width) / size.width, abs(bounds.height) / size.height)
            let coverSize = size * scale
            return Rectangle2D(origin: bounds.center - Vector2D(coverSize) * 0.5, size: coverSize)
        }
    }
}
