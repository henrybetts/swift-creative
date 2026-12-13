/// A triangle, with vertices in any winding order.
public struct Triangle2D: Sendable {
    /// The three vertices.
    public var vertices: (Point2D, Point2D, Point2D)

    /// Creates a triangle with the given vertices.
    public init(vertices: (Point2D, Point2D, Point2D)) {
        self.vertices = vertices
    }

    /// Creates a triangle with the given vertices.
    public init(_ a: Point2D, _ b: Point2D, _ c: Point2D) {
        self.init(vertices: (a, b, c))
    }
}

extension Triangle2D: Hashable {
    public static func == (lhs: Triangle2D, rhs: Triangle2D) -> Bool {
        lhs.vertices == rhs.vertices
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(vertices.0)
        hasher.combine(vertices.1)
        hasher.combine(vertices.2)
    }
}

/// Encoded as an array of vertices, e.g. `[[0, 0], [1, 0], [0, 1]]`.
extension Triangle2D: Codable {
    public init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        self.init(
            try container.decode(Point2D.self),
            try container.decode(Point2D.self),
            try container.decode(Point2D.self))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(vertices.0)
        try container.encode(vertices.1)
        try container.encode(vertices.2)
    }
}

extension Triangle2D: CustomStringConvertible, CustomDebugStringConvertible {
    /// A user-presentable description, e.g. `[(0, 0), (1, 0), (0, 1)]`.
    public var description: String {
        "[\(vertices.0), \(vertices.1), \(vertices.2)]"
    }

    /// A description that constructs the same triangle as Swift code, e.g.
    /// `Triangle2D(Point2D(x: 0.0, y: 0.0), Point2D(x: 1.0, y: 0.0), Point2D(x: 0.0, y: 1.0))`.
    public var debugDescription: String {
        "Triangle2D(\(vertices.0.debugDescription), \(vertices.1.debugDescription), \(vertices.2.debugDescription))"
    }
}

extension Triangle2D: Polygon2DConvertible {
    /// A polygon of this triangle, starting from the first vertex and reordered if needed to wind counter-clockwise.
    public var polygon: Polygon2D {
        let (a, b, c) = vertices
        let ab = b - a
        let ac = c - a
        let isClockwise = ab.x * ac.y - ab.y * ac.x < 0
        return Polygon2D(isClockwise ? [a, c, b] : [a, b, c])
    }

    /// A mesh of this triangle, with its vertices reordered if needed to wind counter-clockwise.
    public var mesh: Mesh2D {
        Mesh2D(positions: polygon.vertices)
    }

    /// The smallest rectangle enclosing this triangle.
    public var boundingRectangle: Rectangle2D {
        let (a, b, c) = vertices
        let minimum = pointwiseMin(pointwiseMin(a, b), c)
        let maximum = pointwiseMax(pointwiseMax(a, b), c)
        return Rectangle2D(origin: minimum, size: Size2D(maximum - minimum))
    }
}

extension Triangle2D: Interpolatable {
    /// Returns the triangle a fraction `amount` of the way from this triangle to `other`, interpolating each vertex
    /// towards the corresponding vertex of `other`.
    ///
    /// `amount` isn't clamped, so values outside `0...1` extrapolate.
    public func interpolated(towards other: Triangle2D, by amount: Float) -> Triangle2D {
        Triangle2D(
            vertices.0.interpolated(towards: other.vertices.0, by: amount),
            vertices.1.interpolated(towards: other.vertices.1, by: amount),
            vertices.2.interpolated(towards: other.vertices.2, by: amount))
    }
}
