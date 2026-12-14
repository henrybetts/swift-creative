import Testing
import WebGPU
@testable import Creative

/// Whether two values are within `tolerance` of each other, by Euclidean distance.
func isApproximatelyEqual<V: SIMDWrapper>(_ a: V, _ b: V, tolerance: Float = 1e-6) -> Bool
where V.RawValue.Scalar == Float {
    let difference = a.rawValue - b.rawValue
    return (difference * difference).sum() <= tolerance * tolerance
}

/// Returns the message of the first validation error raised by `body`, or `nil` if there was none.
@MainActor
func validationError(_ body: () -> Void) -> String? {
    let device = GraphicsDevice.default
    device.device.pushErrorScope(filter: .validation)
    body()
    var message: String?
    device.instance.wait(for: device.device.popErrorScope { result in
        switch result {
        case .success(.noError): break
        case .success(let type): message = "\(type)"
        case .failure(let error): message = error.description
        }
    })
    return message
}

/// Returns a 4×4 texture in quadrants: red and green on top, blue and white below.
@MainActor
func quadrantTexture() -> Texture2D {
    let red: [UInt8] = [255, 0, 0, 255]
    let green: [UInt8] = [0, 255, 0, 255]
    let blue: [UInt8] = [0, 0, 255, 255]
    let white: [UInt8] = [255, 255, 255, 255]
    let pixels = [red, red, green, green, red, red, green, green, blue, blue, white, white, blue, blue, white, white]
    return Texture2D(Image(width: 4, height: 4, pixels: Array(pixels.joined())))
}

/// Draws `scene` with `renderer` to an offscreen `rgba8Unorm` texture of `size` pixels, and returns its pixels row by
/// row from the top.
///
/// `size.width` must be a multiple of 64, so that rows are aligned for copying.
@MainActor
func renderedPixels(of scene: Scene2D, size: Size2D, using renderer: Renderer2D = Renderer2D()) -> [SIMD4<UInt8>] {
    let device = GraphicsDevice.default
    let width = UInt32(size.width)
    let height = UInt32(size.height)
    let texture = device.device.createTexture(descriptor: TextureDescriptor(
        usage: [.renderAttachment, .copySrc],
        dimension: .type2d,
        size: Extent3d(width: width, height: height),
        format: .rgba8Unorm))
    renderer.render(scene, size: size, to: texture.createView(), format: .rgba8Unorm)
    return pixels(of: texture, width: width, height: height).withUnsafeBytes { Array($0.bindMemory(to: SIMD4<UInt8>.self)) }
}

/// Returns the pixels of `texture`, read back from the GPU.
///
/// `texture.width` must be a multiple of 64, so that rows are aligned for copying.
@MainActor
func readBack(_ texture: Texture2D) -> Image {
    let bytes = pixels(of: texture.texture, width: UInt32(texture.width), height: UInt32(texture.height))
    return Image(width: texture.width, height: texture.height, pixels: bytes)
}

/// Copies the pixels of a 4-byte-per-pixel `texture` to a buffer and returns them, row by row from the top.
///
/// `width` must be a multiple of 64, so that rows are aligned for copying.
@MainActor
private func pixels(of texture: Texture, width: UInt32, height: UInt32) -> [UInt8] {
    let device = GraphicsDevice.default
    let byteCount = Int(width * height * 4)
    let buffer = device.device.createBuffer(descriptor: BufferDescriptor(
        usage: [.copyDst, .mapRead],
        size: UInt64(byteCount)))!
    let encoder = device.device.createCommandEncoder()
    encoder.copyTextureToBuffer(
        source: TexelCopyTextureInfo(texture: texture),
        destination: TexelCopyBufferInfo(layout: TexelCopyBufferLayout(bytesPerRow: width * 4), buffer: buffer),
        copySize: Extent3d(width: width, height: height))
    device.device.queue.submit(commands: [encoder.finish()])

    device.instance.wait(for: buffer.mapAsync(mode: .read, callbackMode: .waitAnyOnly) { result in
        if case .failure(let error) = result {
            Issue.record("Failed to map the readback buffer: \(error)")
        }
    })
    return Array(UnsafeRawBufferPointer(start: buffer.getConstMappedRange(offset: 0, size: byteCount), count: byteCount))
}

/// A deterministic SplitMix64 generator, so tests that use randomness are repeatable.
struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
