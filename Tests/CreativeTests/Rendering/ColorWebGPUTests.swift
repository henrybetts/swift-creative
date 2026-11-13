import Testing
import WebGPU
@testable import Creative

@Suite struct ColorWebGPUTests {
    @Test func webGPUColorFromColor() {
        let color = WebGPU.Color(Color(red: 0.5, green: 0.25, blue: 1, alpha: 0.75))
        #expect(color.r == 0.5)
        #expect(color.g == 0.25)
        #expect(color.b == 1)
        #expect(color.a == 0.75)
    }
}
