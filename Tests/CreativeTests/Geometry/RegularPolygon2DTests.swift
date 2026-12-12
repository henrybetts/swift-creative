import Foundation
import Testing
@testable import Creative

@Suite struct RegularPolygon2DTests {
    let polygon = RegularPolygon2D(circumcircle: Circle2D(center: Point2D(1, 2), radius: 3), sideCount: 6)

    @Test func properties() {
        var polygon = polygon
        polygon.circumcircle = Circle2D(center: Point2D(4, 5), radius: 6)
        polygon.sideCount = 8
        #expect(polygon.circumcircle == Circle2D(center: Point2D(4, 5), radius: 6))
        #expect(polygon.sideCount == 8)
    }

    @Test func codable() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let data = try encoder.encode(polygon)
        #expect(String(decoding: data, as: UTF8.self) == #"{"circumcircle":{"center":[1,2],"radius":3},"sideCount":6}"#)
        #expect(try JSONDecoder().decode(RegularPolygon2D.self, from: data) == polygon)
    }

    @Test func description() {
        #expect(polygon.description == "(1, 2) r3 ×6")
    }

    @Test func debugDescription() {
        #expect(polygon.debugDescription
            == "RegularPolygon2D(circumcircle: Circle2D(center: Point2D(x: 1.0, y: 2.0), radius: 3.0), sideCount: 6)")
    }

    @Test func generalPolygon() {
        let square = RegularPolygon2D(circumcircle: Circle2D(center: Point2D(1, 2), radius: 3), sideCount: 4)
        let vertices = square.polygon.vertices
        let expected = [Point2D(4, 2), Point2D(1, 5), Point2D(-2, 2), Point2D(1, -1)]
        #expect(vertices.count == 4)
        #expect(zip(vertices, expected).allSatisfy { isApproximatelyEqual($0, $1) })
    }

    @Test func mesh() {
        let square = RegularPolygon2D(circumcircle: Circle2D(center: Point2D(1, 2), radius: 3), sideCount: 4)
        let mesh = square.mesh
        let expected = [Point2D(4, 2), Point2D(1, 5), Point2D(-2, 2), Point2D(1, -1)]
        #expect(zip(mesh.positions, expected).allSatisfy { isApproximatelyEqual($0, $1) })
        #expect(mesh.positions.count == 4)
        #expect(mesh.indices == [0, 1, 2, 0, 2, 3])
        #expect(mesh.topology == .triangles)
    }

    @Test(arguments: 3...12) func boundingRectangleMatchesPolygon(sideCount: Int) {
        let polygon = RegularPolygon2D(circumcircle: Circle2D(center: Point2D(1, 2), radius: 3), sideCount: sideCount)
        let bounds = polygon.boundingRectangle
        let expected = polygon.polygon.boundingRectangle
        #expect(isApproximatelyEqual(bounds.origin, expected.origin))
        #expect(isApproximatelyEqual(bounds.size, expected.size))
    }

    @Test func triangleMesh() {
        #expect(RegularPolygon2D(circumcircle: Circle2D(center: .origin, radius: 1), sideCount: 3).mesh.indices == [0, 1, 2])
    }
}
