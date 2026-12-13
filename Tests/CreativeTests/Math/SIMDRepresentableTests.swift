import Testing
@testable import Creative

@Suite struct SIMDRepresentableTests {
    @Test func pointwiseMinAndMax() {
        let a = Point2D(1, 4)
        let b = Point2D(3, 2)
        #expect(pointwiseMin(a, b) == Point2D(1, 2))
        #expect(pointwiseMax(a, b) == Point2D(3, 4))
    }

    @Test func pointwiseMinAndMaxIgnoreNaN() {
        // Matches the floating-point SIMD overloads, which return the non-NaN lane.
        let a = Point2D(.nan, 4)
        let b = Point2D(3, 2)
        #expect(pointwiseMin(a, b) == Point2D(3, 2))
        #expect(pointwiseMax(a, b) == Point2D(3, 4))
    }
}
