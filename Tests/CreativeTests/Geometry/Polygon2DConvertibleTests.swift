import Testing
@testable import Creative

@Suite struct Polygon2DConvertibleTests {
    /// A shape that only provides a polygon, so it uses the default mesh.
    struct Square: Polygon2DConvertible {
        var polygon: Polygon2D {
            Polygon2D([Point2D(0, 0), Point2D(1, 0), Point2D(1, 1), Point2D(0, 1)])
        }
    }

    @Test func defaultMeshTriangulatesPolygon() {
        #expect(Square().mesh == Square().polygon.mesh)
    }
}
