import Foundation
import Testing
@testable import Creative

@Suite struct Rectangle2DTests {
    let rectangle = Rectangle2D(x: 1, y: 2, width: 3, height: 4)
    let flipped = Rectangle2D(x: 4, y: 6, width: -3, height: -4)

    @Test func inits() {
        #expect(rectangle == Rectangle2D(origin: Point2D(1, 2), size: Size2D(3, 4)))
    }

    @Test func enclosingPoints() {
        #expect(Rectangle2D(enclosing: [Point2D(4, 2), Point2D(1, 6), Point2D(2, 3)]) == rectangle)
        #expect(Rectangle2D(enclosing: []) == .null)
    }

    @Test func null() {
        #expect(Rectangle2D.null.isNull)
        #expect(!rectangle.isNull)
        #expect(!Rectangle2D(x: 0, y: 0, width: 0, height: 0).isNull)
        #expect(Rectangle2D.null.standardized.isNull)
        #expect(Rectangle2D.null.description == "null")
        #expect(Rectangle2D.null.debugDescription == "Rectangle2D.null")
    }

    @Test func randomPoint() {
        var generator = SeededRandomNumberGenerator(seed: 1)
        for _ in 0..<100 {
            let point = Point2D.random(in: flipped, using: &generator)
            #expect((1...4).contains(point.x) && (2...6).contains(point.y))
        }
        #expect(Point2D.random(in: Rectangle2D(x: 1, y: 2, width: 0, height: 0)) == Point2D(1, 2))
    }

    @Test func union() {
        let other = Rectangle2D(x: 5, y: 0, width: 1, height: 1)
        #expect(rectangle.union(other) == Rectangle2D(x: 1, y: 0, width: 5, height: 6))
        #expect(flipped.union(other) == Rectangle2D(x: 1, y: 0, width: 5, height: 6))
    }

    @Test func unionIncludesZeroSizeRectangle() {
        let point = Rectangle2D(x: 0, y: 0, width: 0, height: 0)
        #expect(rectangle.union(point) == Rectangle2D(x: 0, y: 0, width: 4, height: 6))
    }

    @Test func unionIgnoresNull() {
        #expect(flipped.union(.null) == rectangle)
        #expect(Rectangle2D.null.union(flipped) == rectangle)
        #expect(Rectangle2D.null.union(.null).isNull)
    }

    @Test func intersection() {
        let other = Rectangle2D(x: 3, y: 0, width: 5, height: 3)
        #expect(rectangle.intersection(other) == Rectangle2D(x: 3, y: 2, width: 1, height: 1))
        #expect(flipped.intersection(other) == Rectangle2D(x: 3, y: 2, width: 1, height: 1))
    }

    @Test func intersectionOfTouchingRectangles() {
        let adjacent = Rectangle2D(x: 4, y: 2, width: 1, height: 1)
        #expect(rectangle.intersection(adjacent) == Rectangle2D(x: 4, y: 2, width: 0, height: 1))
    }

    @Test func intersectionOfDisjointRectangles() {
        #expect(rectangle.intersection(Rectangle2D(x: 5, y: 2, width: 1, height: 1)).isNull)
        #expect(rectangle.intersection(.null).isNull)
        #expect(Rectangle2D.null.intersection(rectangle).isNull)
    }

    @Test func intersects() {
        #expect(rectangle.intersects(Rectangle2D(x: 3, y: 0, width: 5, height: 3)))
        #expect(rectangle.intersects(Rectangle2D(x: 4, y: 6, width: 1, height: 1)))
        #expect(!rectangle.intersects(Rectangle2D(x: 5, y: 2, width: 1, height: 1)))
        #expect(!rectangle.intersects(.null))
        #expect(!Rectangle2D.null.intersects(.null))
    }

    @Test func properties() {
        var rectangle = rectangle
        rectangle.origin = Point2D(5, 6)
        rectangle.size.width = 7
        #expect(rectangle == Rectangle2D(x: 5, y: 6, width: 7, height: 4))
    }

    @Test func derivedProperties() {
        #expect(rectangle.width == 3)
        #expect(rectangle.height == 4)
        #expect(rectangle.minX == 1)
        #expect(rectangle.maxX == 4)
        #expect(rectangle.minY == 2)
        #expect(rectangle.maxY == 6)
        #expect(rectangle.center == Point2D(2.5, 4))
    }

    @Test func negativeSize() {
        #expect(flipped.width == -3)
        #expect(flipped.height == -4)
        #expect(flipped.minX == 1)
        #expect(flipped.maxX == 4)
        #expect(flipped.minY == 2)
        #expect(flipped.maxY == 6)
        #expect(flipped.center == Point2D(2.5, 4))
    }

    @Test func standardized() {
        #expect(flipped.standardized == rectangle)
        #expect(rectangle.standardized == rectangle)
    }

    @Test func codable() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let data = try encoder.encode(rectangle)
        #expect(String(decoding: data, as: UTF8.self) == #"{"origin":[1,2],"size":[3,4]}"#)
        #expect(try JSONDecoder().decode(Rectangle2D.self, from: data) == rectangle)
    }

    @Test func description() {
        #expect(rectangle.description == "(1, 2) 3 × 4")
    }

    @Test func debugDescription() {
        #expect(rectangle.debugDescription == "Rectangle2D(x: 1.0, y: 2.0, width: 3.0, height: 4.0)")
    }

    @Test func polygon() {
        let expected = Polygon2D([Point2D(1, 2), Point2D(4, 2), Point2D(4, 6), Point2D(1, 6)])
        #expect(rectangle.polygon == expected)
        #expect(flipped.polygon == expected)
    }

    @Test func mesh() {
        let expected = Mesh2D(
            positions: [Point2D(1, 2), Point2D(4, 2), Point2D(4, 6), Point2D(1, 6)],
            indices: [0, 1, 2, 0, 2, 3])
        #expect(rectangle.mesh == expected)
        #expect(flipped.mesh == expected)
    }

    @Test func boundingRectangle() {
        #expect(rectangle.boundingRectangle == rectangle)
        #expect(flipped.boundingRectangle == rectangle)
    }

    @Test func interpolation() {
        let a = Rectangle2D(x: 0, y: 0, width: 2, height: 2)
        let b = Rectangle2D(x: 4, y: 2, width: 6, height: 4)
        #expect(a.interpolated(towards: b, by: 0.5) == Rectangle2D(x: 2, y: 1, width: 4, height: 3))
    }
}
