import Testing
@testable import Creative

@Suite struct InterpolatableTests {
    @Test func float() {
        let a: Float = 2
        let b: Float = 6
        #expect(a.interpolated(towards: b, by: 0) == 2)
        #expect(a.interpolated(towards: b, by: 0.25) == 3)
        #expect(a.interpolated(towards: b, by: 1) == 6)
    }

    @Test func extrapolation() {
        let a: Float = 2
        let b: Float = 6
        #expect(a.interpolated(towards: b, by: -0.5) == 0)
        #expect(a.interpolated(towards: b, by: 1.5) == 8)
    }

    @Test func exactEndpoint() {
        // `a + (b - a) * t` would give 0.100000024.
        let a: Float = -1
        let b: Float = 0.1
        #expect(a.interpolated(towards: b, by: 1) == b)
    }

    @Test func simd() {
        let a = SIMD3<Float>(0, 2, 4)
        let b = SIMD3<Float>(4, 2, 0)
        #expect(a.interpolated(towards: b, by: 0.5) == SIMD3(2, 2, 2))
    }

    @Test func simdRepresentable() {
        #expect(Vector2D(0, 4).interpolated(towards: Vector2D(4, 0), by: 0.25) == Vector2D(1, 3))
        #expect(Point3D(0, 0, 0).interpolated(towards: Point3D(2, 4, 6), by: 0.5) == Point3D(1, 2, 3))
        #expect(Size2D(2, 2).interpolated(towards: Size2D(4, 6), by: 0.5) == Size2D(3, 4))
    }

    @Test func angle() {
        let a = Angle(radians: 1)
        let b = Angle(radians: 3)
        #expect(a.interpolated(towards: b, by: 0.5) == Angle(radians: 2))
    }

    @Test func angleIsNotWrapped() {
        let angle = Angle.zero.interpolated(towards: .degrees(720), by: 0.5)
        #expect(angle.degrees.isApproximatelyEqual(to: 360))
    }
}
