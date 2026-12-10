import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct RenderPipelineDescriptor2DTests {
    @Test func equalityComparesModulesByIdentity() throws {
        try GraphicsDevice.withDefault {
            let source = ShaderSourceWgsl(code: "@vertex fn vertexMain() -> @builtin(position) vec4f { return vec4f(); }")
            let module = GraphicsDevice.default.device.createShaderModule(descriptor: ShaderModuleDescriptor(nextInChain: source))
            let otherModule = GraphicsDevice.default.device.createShaderModule(descriptor: ShaderModuleDescriptor(nextInChain: source))
            let descriptor = RenderPipelineDescriptor2D(shaderModule: module)
            #expect(RenderPipelineDescriptor2D(shaderModule: module) == descriptor)
            #expect(RenderPipelineDescriptor2D(shaderModule: module).hashValue == descriptor.hashValue)
            #expect(RenderPipelineDescriptor2D(shaderModule: otherModule) != descriptor)
            #expect(RenderPipelineDescriptor2D(shaderModule: module, blend: nil) != descriptor)
            #expect(RenderPipelineDescriptor2D(shaderModule: module, vertexAttributes: [.position, .color]) != descriptor)
        }
    }
}
