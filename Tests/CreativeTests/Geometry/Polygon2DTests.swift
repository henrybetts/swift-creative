import Foundation
import Testing
@testable import Creative

@Suite struct Polygon2DTests {
    let polygon = Polygon2D([Point2D(0, 0), Point2D(1, 0), Point2D(1, 1), Point2D(0, 1)])

    @Test func inits() {
        #expect(polygon == Polygon2D(vertices: [Point2D(0, 0), Point2D(1, 0), Point2D(1, 1), Point2D(0, 1)]))
    }

    @Test func properties() {
        var polygon = polygon
        polygon.vertices.removeLast()
        #expect(polygon.vertices == [Point2D(0, 0), Point2D(1, 0), Point2D(1, 1)])
    }

    @Test func codable() throws {
        let data = try JSONEncoder().encode(polygon)
        #expect(String(decoding: data, as: UTF8.self) == "[[0,0],[1,0],[1,1],[0,1]]")
        #expect(try JSONDecoder().decode(Polygon2D.self, from: data) == polygon)
    }

    @Test func polygonIsSelf() {
        #expect(polygon.polygon == polygon)
    }

    @Test func mesh() {
        let mesh = polygon.mesh
        #expect(mesh.topology == .triangles)
        #expect(Set(mesh.positions) == Set(polygon.vertices))
        #expect(mesh.indices?.count == 6)
    }

    @Test func boundingRectangle() {
        let triangle = Polygon2D([Point2D(-1, 2), Point2D(3, -4), Point2D(0, 5)])
        #expect(triangle.boundingRectangle == Rectangle2D(x: -1, y: -4, width: 4, height: 9))
    }
}
