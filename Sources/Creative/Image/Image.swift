import Foundation

/// An 8-bit RGBA image with straight (non-premultiplied) alpha.
///
/// Pixels are stored row by row, top to bottom, 4 bytes per pixel.
public struct Image {
    /// The width in pixels.
    public let width: Int

    /// The height in pixels.
    public let height: Int

    /// The pixel data, `width * height * 4` bytes.
    ///
    /// Use ``withUnsafeMutableBytes(_:)`` to modify pixels in place.
    public private(set) var pixels: [UInt8]

    /// Creates an image from existing pixel data.
    public init(width: Int, height: Int, pixels: [UInt8]) {
        precondition(pixels.count == width * height * 4, "Pixel data must be width * height * 4 bytes")
        self.width = width
        self.height = height
        self.pixels = pixels
    }

    /// Calls `body` with a pointer to the pixel data, for modifying pixels in place.
    ///
    /// The buffer is `width * height * 4` bytes and its size can't change.
    public mutating func withUnsafeMutableBytes<Result>(
        _ body: (UnsafeMutableRawBufferPointer) throws -> Result
    ) rethrows -> Result {
        try pixels.withUnsafeMutableBytes(body)
    }
}

/// An error thrown when image data can't be decoded.
public enum ImageDecodingError: Error, Equatable, CustomStringConvertible {
    /// The data isn't in a supported image format.
    case unsupportedFormat

    /// The decoder rejected the data, for example because it is truncated or corrupt.
    case decodingFailed(String)

    /// The decoded pixels would exceed the 512 MiB limit.
    case tooLarge

    public var description: String {
        switch self {
        case .unsupportedFormat: "unsupported image format"
        case .decodingFailed(let message): message
        case .tooLarge: "image is too large"
        }
    }
}

extension Image {
    /// The largest pixel data, in bytes, that decoding will allocate: 512 MiB.
    ///
    /// Image headers can claim dimensions far larger than the file, so decoding checks this
    /// before allocating, rather than trusting the header.
    static let maxByteCount = 512 * 1024 * 1024

    /// Loads and decodes the image file at the given URL.
    public init(contentsOf url: URL) throws {
        try self.init(decoding: Data(contentsOf: url))
    }

    /// Loads and decodes the image file at the given path.
    public init(contentsOfFile path: String) throws {
        try self.init(contentsOf: URL(fileURLWithPath: path))
    }
}
