/// An axis-aligned rectangle.
///
/// The size may be negative, in which case `origin` isn't the minimum corner. Use `standardized` to get an
/// equivalent rectangle with a non-negative size.
public struct Rectangle2D: Hashable, Codable, Sendable {
    /// The corner the size extends from.
    public var origin: Point2D

    /// The extent from `origin`, which may be negative.
    public var size: Size2D

    /// Creates a rectangle with the given origin and size.
    public init(origin: Point2D, size: Size2D) {
        self.origin = origin
        self.size = size
    }

    /// Creates a rectangle with the given origin and size components.
    public init(x: Float, y: Float, width: Float, height: Float) {
        self.init(origin: Point2D(x, y), size: Size2D(width, height))
    }

    /// Creates the smallest rectangle enclosing `points`, or `null` if there are none.
    public init(enclosing points: some Sequence<Point2D>) {
        var iterator = points.makeIterator()
        guard let first = iterator.next() else {
            self = .null
            return
        }
        var minimum = first
        var maximum = first
        while let point = iterator.next() {
            minimum = pointwiseMin(minimum, point)
            maximum = pointwiseMax(maximum, point)
        }
        self.init(origin: minimum, size: Size2D(maximum - minimum))
    }
}

extension Rectangle2D {
    /// A rectangle representing no area or position, such as the bounds of no points.
    ///
    /// Its origin is at positive infinity and its size is zero. `union(_:)` ignores it, and it can only be encoded
    /// by encoders that support non-finite floats.
    public static let null = Rectangle2D(x: .infinity, y: .infinity, width: 0, height: 0)

    /// Whether this is the `null` rectangle, or otherwise has an origin at positive infinity.
    public var isNull: Bool {
        origin.x == .infinity || origin.y == .infinity
    }

    /// The signed width.
    public var width: Float { size.width }

    /// The signed height.
    public var height: Float { size.height }

    /// The smallest x coordinate.
    public var minX: Float { min(origin.x, origin.x + size.width) }

    /// The largest x coordinate.
    public var maxX: Float { max(origin.x, origin.x + size.width) }

    /// The smallest y coordinate.
    public var minY: Float { min(origin.y, origin.y + size.height) }

    /// The largest y coordinate.
    public var maxY: Float { max(origin.y, origin.y + size.height) }

    /// The center point.
    public var center: Point2D {
        origin + Vector2D(size) * 0.5
    }

    /// An equivalent rectangle with a non-negative size, whose origin is the minimum corner.
    public var standardized: Rectangle2D {
        Rectangle2D(x: minX, y: minY, width: abs(size.width), height: abs(size.height))
    }

    /// Returns the smallest standardized rectangle enclosing both this rectangle and `other`.
    ///
    /// If either rectangle is `null`, returns the other one, standardized.
    public func union(_ other: Rectangle2D) -> Rectangle2D {
        if isNull { return other.standardized }
        if other.isNull { return standardized }
        let minX = min(minX, other.minX)
        let minY = min(minY, other.minY)
        return Rectangle2D(x: minX, y: minY, width: max(maxX, other.maxX) - minX, height: max(maxY, other.maxY) - minY)
    }

    /// Returns the standardized rectangle where this rectangle and `other` overlap, or `null` if they don't.
    ///
    /// Touching rectangles count as overlapping, so sharing just an edge or corner gives a zero-width or
    /// zero-height result rather than `null`.
    public func intersection(_ other: Rectangle2D) -> Rectangle2D {
        if isNull || other.isNull { return .null }
        let minX = max(minX, other.minX)
        let minY = max(minY, other.minY)
        let maxX = min(maxX, other.maxX)
        let maxY = min(maxY, other.maxY)
        guard minX <= maxX, minY <= maxY else { return .null }
        return Rectangle2D(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    /// Whether this rectangle and `other` overlap, matching whether `intersection(_:)` is non-null.
    public func intersects(_ other: Rectangle2D) -> Bool {
        !isNull && !other.isNull
            && minX <= other.maxX && other.minX <= maxX
            && minY <= other.maxY && other.minY <= maxY
    }
}

extension Rectangle2D: CustomStringConvertible, CustomDebugStringConvertible {
    /// A user-presentable description, e.g. `(1, 2) 3 × 4`, or `null`.
    public var description: String {
        isNull ? "null" : "\(origin) \(size)"
    }

    /// A description that constructs the same rectangle as Swift code, e.g.
    /// `Rectangle2D(x: 1.0, y: 2.0, width: 3.0, height: 4.0)`, or `Rectangle2D.null`.
    public var debugDescription: String {
        if isNull { return "Rectangle2D.null" }
        return "Rectangle2D(x: \(origin.x), y: \(origin.y), width: \(size.width), height: \(size.height))"
    }
}

extension Rectangle2D: Polygon2DConvertible {
    /// A polygon of this rectangle's corners, starting from the minimum corner.
    public var polygon: Polygon2D {
        Polygon2D([Point2D(minX, minY), Point2D(maxX, minY), Point2D(maxX, maxY), Point2D(minX, maxY)])
    }

    /// A mesh of this rectangle as two triangles, starting from the minimum corner.
    public var mesh: Mesh2D {
        Mesh2D(positions: polygon.vertices, indices: [0, 1, 2, 0, 2, 3])
    }

    /// This rectangle, standardized.
    public var boundingRectangle: Rectangle2D {
        standardized
    }
}

extension Rectangle2D: Interpolatable {
    /// Returns the rectangle a fraction `amount` of the way from this rectangle to `other`, interpolating origin and size.
    ///
    /// `amount` isn't clamped, so values outside `0...1` extrapolate. Interpolating with `null` gives a non-finite result.
    public func interpolated(towards other: Rectangle2D, by amount: Float) -> Rectangle2D {
        Rectangle2D(
            origin: origin.interpolated(towards: other.origin, by: amount),
            size: size.interpolated(towards: other.size, by: amount))
    }
}

extension Point2D {
    /// Returns a random point within `rectangle`, uniformly distributed over its area.
    ///
    /// - Precondition: `rectangle` isn't `null`.
    public static func random(in rectangle: Rectangle2D) -> Point2D {
        var generator = SystemRandomNumberGenerator()
        return random(in: rectangle, using: &generator)
    }

    /// Returns a random point within `rectangle`, uniformly distributed over its area, using `generator`.
    ///
    /// - Precondition: `rectangle` isn't `null`.
    public static func random(in rectangle: Rectangle2D, using generator: inout some RandomNumberGenerator) -> Point2D {
        precondition(!rectangle.isNull, "Can't choose a random point in a null rectangle")
        return random(x: rectangle.minX...rectangle.maxX, y: rectangle.minY...rectangle.maxY, using: &generator)
    }
}
