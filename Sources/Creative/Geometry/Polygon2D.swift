/// A closed polygon, whose last vertex connects back to the first.
///
/// Vertices may wind in either direction.
public struct Polygon2D: Hashable, Sendable {
    /// The vertices in order, which are expected to number at least 3.
    public var vertices: [Point2D]

    /// Creates a polygon with the given vertices.
    public init(vertices: [Point2D]) {
        self.vertices = vertices
    }

    /// Creates a polygon with the given vertices.
    public init(_ vertices: [Point2D]) {
        self.init(vertices: vertices)
    }

    /// The smallest rectangle enclosing every vertex, or an empty rectangle at the origin if there are none.
    public var boundingRectangle: Rectangle2D {
        Rectangle2D(enclosing: vertices)
    }
}

/// Encoded as an array of vertices, e.g. `[[0, 0], [1, 0], [0, 1]]`.
extension Polygon2D: Codable {
    public init(from decoder: any Decoder) throws {
        self.init(try decoder.singleValueContainer().decode([Point2D].self))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(vertices)
    }
}

extension Polygon2D: Polygon2DConvertible {
    /// The polygon itself.
    public var polygon: Polygon2D {
        self
    }

    /// A triangulation of this polygon, which is empty if the polygon encloses no area.
    ///
    /// Self-intersecting polygons are filled using the nonzero rule. The mesh vertices may differ from the polygon's,
    /// since duplicates are merged and intersections add new vertices.
    public var mesh: Mesh2D {
        let (vertices, indices) = tessellate([vertices])
        return Mesh2D(positions: vertices, indices: indices)
    }
}
