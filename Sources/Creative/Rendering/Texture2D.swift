import Foundation
import WebGPU

/// An image uploaded to the GPU, ready for shaders to read.
///
/// A `Texture2D` is immutable. To change its pixels, create a new one from the updated image.
@MainActor
public final class Texture2D {
    /// The width in pixels.
    public let width: Int

    /// The height in pixels.
    public let height: Int

    /// The GPU texture, in `rgba8UnormSrgb` format.
    let texture: Texture

    /// The view that shaders bind to, created once so bind groups stay valid.
    let view: TextureView

    /// Creates a texture from an image, using the default device.
    ///
    /// The image must be at least 1×1 pixels, and no larger than the device's maximum texture size in either dimension.
    public convenience init(_ image: Image) {
        self.init(width: image.width, height: image.height, pixels: image.pixels)
    }

    /// Creates a texture from 8-bit sRGB RGBA pixels with straight alpha, stored row by row from the top, using the
    /// default device.
    ///
    /// `pixels` must be `width * height * 4` bytes, and is copied, so it can be a temporary buffer such as an
    /// `UnsafeRawBufferPointer`. The size must be at least 1×1 pixels, and no larger than the device's maximum texture
    /// size in either dimension.
    public init(width: Int, height: Int, pixels: some ContiguousBytes) {
        let device = GraphicsDevice.default.device
        let maxDimension = Int(device.limits.maxTextureDimension2d)
        precondition(width > 0 && height > 0, "Texture2D needs at least 1×1 pixels, not \(width)×\(height)")
        precondition(
            width <= maxDimension && height <= maxDimension,
            "\(width)×\(height) pixels exceeds the GPU's maximum texture size of \(maxDimension)×\(maxDimension)")

        self.width = width
        self.height = height
        let size = Extent3d(width: UInt32(width), height: UInt32(height))
        texture = device.createTexture(descriptor: TextureDescriptor(
            usage: [.textureBinding, .copyDst, .copySrc],
            dimension: .type2d,
            size: size,
            format: .rgba8UnormSrgb))
        view = texture.createView()

        pixels.withUnsafeBytes { bytes in
            precondition(bytes.count == width * height * 4, "Pixel data must be width * height * 4 bytes")
            device.queue.writeTexture(
                destination: TexelCopyTextureInfo(texture: texture),
                data: bytes.baseAddress!,
                dataSize: bytes.count,
                dataLayout: TexelCopyBufferLayout(bytesPerRow: UInt32(width * 4), rowsPerImage: UInt32(height)),
                writeSize: size)
        }
    }
}

extension Texture2D {
    /// A 1×1 opaque white texture on the default device.
    ///
    /// The same texture is returned for as long as the default device exists.
    static var white: Texture2D {
        GraphicsDevice.default.whiteTexture
    }
}
