/// A circle.
public struct Circle2D: Hashable, Codable, Sendable {
    /// The center point.
    public var center: Point2D

    /// The radius, which is expected to be non-negative.
    public var radius: Float

    /// Creates a circle with the given center and radius.
    public init(center: Point2D, radius: Float) {
        self.center = center
        self.radius = radius
    }
}

extension Circle2D: CustomStringConvertible, CustomDebugStringConvertible {
    /// A user-presentable description, e.g. `(1, 2) r3`.
    public var description: String {
        "\(center) r\(radius.displayDescription)"
    }

    /// A description that constructs the same circle as Swift code, e.g.
    /// `Circle2D(center: Point2D(x: 1.0, y: 2.0), radius: 3.0)`.
    public var debugDescription: String {
        "Circle2D(center: \(center.debugDescription), radius: \(radius))"
    }
}

extension Circle2D: Polygon2DConvertible {
    /// A polygon approximating this circle with 64 segments.
    public var polygon: Polygon2D {
        polygon(segmentCount: 64)
    }

    /// A polygon approximating this circle with a regular polygon of `segmentCount` sides, which is expected to be
    /// at least 3.
    ///
    /// The polygon's vertices lie on the circle.
    public func polygon(segmentCount: Int) -> Polygon2D {
        RegularPolygon2D(circumcircle: self, sideCount: segmentCount).polygon
    }

    /// A mesh approximating this circle with 64 segments.
    public var mesh: Mesh2D {
        mesh(segmentCount: 64)
    }

    /// A mesh approximating this circle with a regular polygon of `segmentCount` sides, which is expected to be
    /// at least 3.
    ///
    /// The polygon's vertices lie on the circle.
    public func mesh(segmentCount: Int) -> Mesh2D {
        RegularPolygon2D(circumcircle: self, sideCount: segmentCount).mesh
    }

    /// The smallest rectangle enclosing this circle exactly, rather than its polygon approximation.
    public var boundingRectangle: Rectangle2D {
        Rectangle2D(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius)
    }
}

extension Circle2D: Interpolatable {
    /// Returns the circle a fraction `amount` of the way from this circle to `other`, interpolating center and radius.
    ///
    /// `amount` isn't clamped, so values outside `0...1` extrapolate and may give a negative radius.
    public func interpolated(towards other: Circle2D, by amount: Float) -> Circle2D {
        Circle2D(
            center: center.interpolated(towards: other.center, by: amount),
            radius: radius.interpolated(towards: other.radius, by: amount))
    }
}
