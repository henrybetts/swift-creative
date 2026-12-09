import Testing
@testable import Creative

@MainActor @Suite struct MeshNode2DTests {
    let size = Size2D(64, 64)

    @Test func drawsMeshWithMaterial() throws {
        try GPUDevice.withDefault {
            let scene = Scene2D()
            let node = MeshNode2D(
                mesh: Rectangle2D(x: 0, y: 0, width: 32, height: 32),
                material: ColorMaterial(color: .red),
                position: Point2D(16, 16))
            scene.rootNode.addChild(node)

            let pixels = renderedPixels(of: scene, size: size)
            // Rows run from the top, so world y = 32 is row 31.
            #expect(pixels[32 * 64 + 32] == SIMD4(255, 0, 0, 255))
            #expect(pixels[8 * 64 + 8] == SIMD4(0, 0, 0, 255))
        }
    }

    @Test func childrenDrawOverParents() throws {
        try GPUDevice.withDefault {
            let scene = Scene2D()
            let mesh = GPUMesh(Rectangle2D(x: 0, y: 0, width: 64, height: 64))
            let parent = MeshNode2D(mesh: mesh, material: ColorMaterial(color: .red))
            parent.addChild(MeshNode2D(mesh: mesh, material: ColorMaterial(color: .blue), scale: Size2D(0.5, 0.5)))
            scene.rootNode.addChild(parent)

            let pixels = renderedPixels(of: scene, size: size)
            #expect(pixels[48 * 64 + 16] == SIMD4(0, 0, 255, 255))
            #expect(pixels[16 * 64 + 48] == SIMD4(255, 0, 0, 255))
        }
    }

    @Test func drawsNothingWithoutMaterial() throws {
        try GPUDevice.withDefault {
            let scene = Scene2D()
            scene.rootNode.addChild(MeshNode2D(mesh: GPUMesh(Rectangle2D(x: 0, y: 0, width: 64, height: 64))))
            #expect(renderedPixels(of: scene, size: size).allSatisfy { $0 == SIMD4(0, 0, 0, 255) })
        }
    }

    @Test func rebuildsPipelineWhenMaterialChanges() throws {
        try GPUDevice.withDefault {
            let scene = Scene2D()
            let node = MeshNode2D(mesh: GPUMesh(Rectangle2D(x: 0, y: 0, width: 64, height: 64)), material: ColorMaterial(color: .red))
            scene.rootNode.addChild(node)
            _ = renderedPixels(of: scene, size: size)
            node.material = ColorMaterial(color: .green)
            #expect(renderedPixels(of: scene, size: size)[0] == SIMD4(0, 255, 0, 255))
        }
    }
}
