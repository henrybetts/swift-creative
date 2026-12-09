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
}
