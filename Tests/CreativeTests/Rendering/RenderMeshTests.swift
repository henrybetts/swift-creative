import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct RenderMeshTests {
    let quad = Mesh2D(
        positions: [Point2D(0, 0), Point2D(1, 0), Point2D(1, 1), Point2D(0, 1)],
        colors: Array(repeating: .white, count: 4),
        textureCoordinates: [Point2D(0, 1), Point2D(1, 1), Point2D(1, 0), Point2D(0, 0)],
        indices: [0, 1, 2, 0, 2, 3])

    @Test func indexedMesh() throws {
        try GraphicsDevice.withDefault {
            let mesh = RenderMesh(quad)
            #expect(mesh.positionBuffer.size == 4 * 8)
            #expect(mesh.colorBuffer?.size == 4 * 16)
            #expect(mesh.textureCoordinateBuffer?.size == 4 * 8)
            #expect(mesh.indexBuffer?.size == 6 * 4)
            #expect(mesh.positionBuffer.usage == .vertex)
            #expect(mesh.indexBuffer?.usage == .index)
            #expect(mesh.count == 6)
            #expect(mesh.topology == .triangleList)
        }
    }

    @Test func positionsOnly() throws {
        try GraphicsDevice.withDefault {
            let mesh = RenderMesh(Mesh2D(positions: [Point2D(0, 0), Point2D(1, 0), Point2D(1, 1)], topology: .lineStrip))
            #expect(mesh.positionBuffer.size == 3 * 8)
            #expect(mesh.colorBuffer == nil)
            #expect(mesh.textureCoordinateBuffer == nil)
            #expect(mesh.indexBuffer == nil)
            #expect(mesh.count == 3)
            #expect(mesh.topology == .lineStrip)
        }
    }

    @Test func emptyMesh() throws {
        try GraphicsDevice.withDefault {
            let mesh = RenderMesh(Mesh2D())
            #expect(mesh.positionBuffer.size == 0)
            #expect(mesh.count == 0)
        }
    }

    @Test func shape() throws {
        try GraphicsDevice.withDefault {
            let mesh = RenderMesh(Rectangle2D(x: 0, y: 0, width: 1, height: 1))
            #expect(mesh.positionBuffer.size == 4 * 8)
            #expect(mesh.indexBuffer?.size == 6 * 4)
            #expect(mesh.count == 6)
        }
    }
}
