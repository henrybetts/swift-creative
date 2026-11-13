import Testing
import WebGPU
@testable import Creative

@Suite struct MeshTopologyWebGPUTests {
    @Test func primitiveTopologyFromMeshTopology() {
        #expect(PrimitiveTopology(MeshTopology.points) == .pointList)
        #expect(PrimitiveTopology(MeshTopology.lines) == .lineList)
        #expect(PrimitiveTopology(MeshTopology.lineStrip) == .lineStrip)
        #expect(PrimitiveTopology(MeshTopology.triangles) == .triangleList)
        #expect(PrimitiveTopology(MeshTopology.triangleStrip) == .triangleStrip)
    }
}
