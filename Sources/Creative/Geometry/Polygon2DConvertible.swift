/// A type that can be represented as a 2D polygon.
public protocol Polygon2DConvertible: Mesh2DConvertible {
    /// A polygon representing this value.
    var polygon: Polygon2D { get }
}

extension Polygon2DConvertible {
    /// A triangulation of `polygon`.
    ///
    /// Conforming types with a simpler triangulation can provide their own.
    public var mesh: Mesh2D {
        polygon.mesh
    }
}
