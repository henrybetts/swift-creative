/// A regular polygon, with its vertices evenly spaced around a circumscribed circle.
///
/// The first vertex lies on the circumcircle at angle 0, directly +x of the center.
public struct RegularPolygon2D: Hashable, Codable, Sendable {
    /// The circle passing through every vertex.
    public var circumcircle: Circle2D

    /// The number of sides, which is expected to be at least 3.
    public var sideCount: Int

    /// Creates a regular polygon with the given circumcircle and number of sides.
    public init(circumcircle: Circle2D, sideCount: Int) {
        self.circumcircle = circumcircle
        self.sideCount = sideCount
    }
}

extension RegularPolygon2D: CustomStringConvertible, CustomDebugStringConvertible {
    /// A user-presentable description, e.g. `(1, 2) r3 ×6`.
    public var description: String {
        "\(circumcircle) ×\(sideCount)"
    }

    /// A description that constructs the same polygon as Swift code, e.g.
    /// `RegularPolygon2D(circumcircle: Circle2D(center: Point2D(x: 1.0, y: 2.0), radius: 3.0), sideCount: 6)`.
    public var debugDescription: String {
        "RegularPolygon2D(circumcircle: \(circumcircle.debugDescription), sideCount: \(sideCount))"
    }
}

extension RegularPolygon2D: Polygon2DConvertible {
    /// A general polygon with the same vertices, starting at angle 0.
    public var polygon: Polygon2D {
        precondition(sideCount >= 3, "A regular polygon needs at least 3 sides, not \(sideCount)")
        return Polygon2D((0..<sideCount).map(vertex))
    }

    /// The smallest rectangle enclosing this polygon.
    public var boundingRectangle: Rectangle2D {
        precondition(sideCount >= 3, "A regular polygon needs at least 3 sides, not \(sideCount)")
        // The extreme vertex in each axis direction is the one whose angle is nearest that direction.
        let nearestIndices = (0..<4).map { quarter in (sideCount * quarter + 2) / 4 % sideCount }
        return Rectangle2D(enclosing: nearestIndices.map(vertex))
    }

    /// The vertex at `index`, counter-clockwise from angle 0.
    private func vertex(_ index: Int) -> Point2D {
        let angle = Angle.fullTurn * Float(index) / Float(sideCount)
        return circumcircle.center + Vector2D(cos(angle), sin(angle)) * circumcircle.radius
    }

    /// A mesh of this polygon as a fan of triangles from the first vertex.
    public var mesh: Mesh2D {
        let indices = (1..<UInt32(sideCount - 1)).flatMap { i -> [UInt32] in [0, i, i + 1] }
        return Mesh2D(positions: polygon.vertices, indices: indices)
    }
}
