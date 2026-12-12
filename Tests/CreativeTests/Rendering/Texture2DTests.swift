import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct Texture2DTests {
    @Test func uploadsPixels() throws {
        try GraphicsDevice.withDefault {
            let pixels = (0..<64 * 3 * 4).map { UInt8($0 % 256) }
            let image = Image(width: 64, height: 3, pixels: pixels)
            let texture = Texture2D(image)
            #expect(texture.width == 64)
            #expect(texture.height == 3)
            #expect(readBack(texture).pixels == pixels)
        }
    }

    @Test func uploadsRawPixels() throws {
        try GraphicsDevice.withDefault {
            let pixels = (0..<64 * 2 * 4).map { UInt8($0 % 256) }
            let texture = pixels.withUnsafeBytes { Texture2D(width: 64, height: 2, pixels: $0) }
            #expect(texture.width == 64)
            #expect(texture.height == 2)
            #expect(readBack(texture).pixels == pixels)
        }
    }

    @Test func textureDescriptor() throws {
        try GraphicsDevice.withDefault {
            let texture = Texture2D(Image(width: 1, height: 1, pixels: [255, 0, 0, 255]))
            #expect(texture.texture.format == .rgba8UnormSrgb)
            #expect(texture.texture.usage.contains(.textureBinding))
            #expect(texture.texture.mipLevelCount == 1)
        }
    }

    @Test func white() throws {
        try GraphicsDevice.withDefault {
            #expect(Texture2D.white.width == 1)
            #expect(Texture2D.white.height == 1)
            #expect(Texture2D.white === Texture2D.white)
        }
    }
}
