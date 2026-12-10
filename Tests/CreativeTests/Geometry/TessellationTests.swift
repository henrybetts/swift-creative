import Testing
@testable import Creative

@Suite struct TessellationTests {
    let square = [Point2D(0, 0), Point2D(1, 0), Point2D(1, 1), Point2D(0, 1)]

    @Test func convex() {
        let result = tessellate([square])
        #expect(result.vertices.count == 4)
        #expect(triangleAreas(result).count == 2)
        #expect(totalArea(result) == 1)
    }

    @Test func concave() {
        let lShape = [Point2D(0, 0), Point2D(2, 0), Point2D(2, 1), Point2D(1, 1), Point2D(1, 2), Point2D(0, 2)]
        let result = tessellate([lShape])
        #expect(triangleAreas(result).count == 4)
        #expect(totalArea(result) == 3)
    }

    @Test func clockwise() {
        let result = tessellate([square.reversed()])
        #expect(triangleAreas(result).count == 2)
        #expect(totalArea(result) == 1)
    }

    @Test func selfIntersecting() {
        let bowtie = [Point2D(0, 0), Point2D(2, 2), Point2D(2, 0), Point2D(0, 2)]
        let result = tessellate([bowtie])
        #expect(result.vertices.contains(Point2D(1, 1)))
        #expect(triangleAreas(result).count == 2)
        #expect(totalArea(result) == 2)
    }

    @Test func hole() {
        let outer = [Point2D(0, 0), Point2D(3, 0), Point2D(3, 3), Point2D(0, 3)]
        let inner = [Point2D(1, 1), Point2D(1, 2), Point2D(2, 2), Point2D(2, 1)]
        #expect(totalArea(tessellate([outer, inner])) == 8)
    }

    @Test func overlapping() {
        let a = [Point2D(0, 0), Point2D(2, 0), Point2D(2, 2), Point2D(0, 2)]
        let b = [Point2D(1, 1), Point2D(3, 1), Point2D(3, 3), Point2D(1, 3)]
        #expect(totalArea(tessellate([a, b])) == 7)
    }

    @Test func degenerate() {
        #expect(tessellate([]).indices == [])
        #expect(tessellate([[]]).indices == [])
        #expect(tessellate([[Point2D(0, 0), Point2D(1, 0)]]).indices == [])
        #expect(tessellate([[Point2D(0, 0), Point2D(1, 0), Point2D(2, 0)]]).indices == [])
    }

    /// The signed area of each triangle, which is positive for counterclockwise triangles.
    func triangleAreas(_ result: (vertices: [Point2D], indices: [UInt32])) -> [Float] {
        stride(from: 0, to: result.indices.count, by: 3).map { i in
            let a = result.vertices[Int(result.indices[i])]
            let b = result.vertices[Int(result.indices[i + 1])]
            let c = result.vertices[Int(result.indices[i + 2])]
            return ((b.x - a.x) * (c.y - a.y) - (c.x - a.x) * (b.y - a.y)) / 2
        }
    }

    /// The total area, expecting every triangle to be counterclockwise or degenerate.
    func totalArea(_ result: (vertices: [Point2D], indices: [UInt32])) -> Float {
        let areas = triangleAreas(result)
        #expect(areas.allSatisfy { $0 >= 0 })
        return areas.reduce(0, +)
    }
}
