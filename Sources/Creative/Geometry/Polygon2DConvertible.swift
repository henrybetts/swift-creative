/// A type that can be represented as a 2D polygon.
public protocol Polygon2DConvertible {
    /// A polygon representing this value.
    var polygon: Polygon2D { get }
}
