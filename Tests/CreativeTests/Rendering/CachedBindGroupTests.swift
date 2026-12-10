import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct CachedBindGroupTests {
    @Test func rebuildsOnlyWhenResourcesChange() throws {
        try GraphicsDevice.withDefault {
            var cache = CachedBindGroup(layout: ObjectBindings.makeBindGroupLayout())
            let bindings = ObjectBindings()
            let bindGroup = cache.bindGroup(for: bindings.prepareBindGroupEntries())
            bindings.uniform.value.worldFromLocal = ProjectiveTransform2D(translation: Vector2D(1, 2))
            #expect(cache.bindGroup(for: bindings.prepareBindGroupEntries()) === bindGroup)
            #expect(cache.bindGroup(for: ObjectBindings().prepareBindGroupEntries()) !== bindGroup)
        }
    }
}
