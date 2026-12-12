import Testing
@testable import Creative

@Suite struct Polygon2DConvertibleTests {
    /// A shape that only provides a polygon, so it uses the default mesh and bounding rectangle.
    struct Square: Polygon2DConvertible {
        var polygon: Polygon2D {
            Polygon2D([Point2D(0, 0), Point2D(1, 0), Point2D(1, 1), Point2D(0, 1)])
        }
    }

    @Test func defaultMeshTriangulatesPolygon() {
        #expect(Square().mesh == Square().polygon.mesh)
    }

    @Test func defaultBoundingRectangleEnclosesPolygon() {
        #expect(Square().boundingRectangle == Rectangle2D(x: 0, y: 0, width: 1, height: 1))
    }
}
