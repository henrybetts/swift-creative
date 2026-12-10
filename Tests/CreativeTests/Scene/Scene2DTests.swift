import Testing
@testable import Creative

@MainActor @Suite struct Scene2DTests {
    @Test func viewUniformMapsVisibleWorldToClipSpace() {
        let uniform = Scene2D().viewUniform(size: Size2D(800, 600))
        let clipFromWorld = uniform.clipFromView * uniform.viewFromWorld
        #expect(isApproximatelyEqual(clipFromWorld * Point2D(0, 0), Point2D(-1, -1)))
        #expect(isApproximatelyEqual(clipFromWorld * Point2D(400, 300), Point2D(0, 0)))
        #expect(isApproximatelyEqual(clipFromWorld * Point2D(800, 600), Point2D(1, 1)))
    }

    @Test func renderItemsAreParentFirstWithWorldTransforms() throws {
        try GraphicsDevice.withDefault {
            let scene = Scene2D()
            let mesh = RenderMesh(Rectangle2D(x: 0, y: 0, width: 1, height: 1))
            let material = ColorMaterial()
            let parent = MeshNode2D(mesh: mesh, material: material, position: Point2D(10, 0))
            let empty = Node2D(position: Point2D(0, 5))
            let child = MeshNode2D(mesh: mesh, material: material, position: Point2D(1, 0))
            scene.rootNode.addChild(parent)
            parent.addChild(empty)
            empty.addChild(child)

            let items = scene.renderItems()
            #expect(items.map(\.id) == [ObjectIdentifier(parent), ObjectIdentifier(child)])
            #expect(items.map(\.worldFromLocal) == [parent.worldTransform, child.worldTransform])
        }
    }
}
