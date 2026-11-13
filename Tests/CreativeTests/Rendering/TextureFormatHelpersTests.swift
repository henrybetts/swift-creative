import Testing
import WebGPU
@testable import Creative

@Suite struct TextureFormatHelpersTests {
    @Test func preferredSurfaceFormatPrefersSRGB() {
        #expect(TextureFormat.preferredSurfaceFormat(from: [.bgra8Unorm, .bgra8UnormSrgb]) == .bgra8UnormSrgb)
    }

    @Test func preferredSurfaceFormatFallsBackToFirst() {
        #expect(TextureFormat.preferredSurfaceFormat(from: [.rgba16Float, .bgra8Unorm]) == .rgba16Float)
        #expect(TextureFormat.preferredSurfaceFormat(from: []) == nil)
    }
}
