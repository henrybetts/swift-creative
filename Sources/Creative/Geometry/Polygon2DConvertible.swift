/// A type that can be represented as a 2D polygon.
public protocol Polygon2DConvertible: Mesh2DConvertible {
    /// A polygon representing this value.
    var polygon: Polygon2D { get }

    /// The smallest rectangle enclosing this value.
    var boundingRectangle: Rectangle2D { get }
}

extension Polygon2DConvertible {
    /// A triangulation of `polygon`.
    ///
    /// Conforming types with a simpler triangulation can provide their own.
    public var mesh: Mesh2D {
        polygon.mesh
    }

    /// The bounding rectangle of `polygon`.
    ///
    /// Conforming types whose polygon only approximates them, or with a cheaper calculation, can provide their own.
    public var boundingRectangle: Rectangle2D {
        polygon.boundingRectangle
    }
}
