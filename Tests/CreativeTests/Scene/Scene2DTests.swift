import Testing
@testable import Creative

@MainActor @Suite struct Scene2DTests {
    @Test func bindingsMapVisibleWorldToClipSpace() {
        let scene = Scene2D()
        scene.updateBindings(size: Size2D(800, 600))
        let uniform = scene.bindings.uniform.value
        let clipFromWorld = uniform.clipFromView * uniform.viewFromWorld
        #expect(isApproximatelyEqual(clipFromWorld * Point2D(0, 0), Point2D(-1, -1)))
        #expect(isApproximatelyEqual(clipFromWorld * Point2D(400, 300), Point2D(0, 0)))
        #expect(isApproximatelyEqual(clipFromWorld * Point2D(800, 600), Point2D(1, 1)))
    }
}
