internal import Cwuffs
import Foundation

extension Image {
    /// Decodes the given image data.
    public init(decoding data: some ContiguousBytes) throws {
        self = try data.withWuffsSlice { input in
            // Pick a decoder from the file's magic number.
            let fourcc = wuffs_base__magic_number_guess_fourcc(input, true)
            let decoder = try WuffsImageDecoder(fourcc: fourcc)

            // A closed reader holding the whole file, so there's no streaming.
            var source = wuffs_base__slice_u8__reader(input, true)

            // Read the header for the dimensions.
            var imageConfig = try decoder.decodeImageConfig(from: &source)
            let width = Int(wuffs_base__pixel_config__width(&imageConfig.pixcfg))
            let height = Int(wuffs_base__pixel_config__height(&imageConfig.pixcfg))

            // Wuffs caps each dimension at 0xFFFFFF, so this can't overflow.
            let byteCount = width * height * 4
            guard byteCount <= Image.maxByteCount else {
                throw ImageDecodingError.tooLarge
            }

            // Wuffs converts from the source format to the format we ask for.
            wuffs_base__pixel_config__set(
                &imageConfig.pixcfg,
                WUFFS_BASE__PIXEL_FORMAT__RGBA_NONPREMUL,
                UInt32(WUFFS_BASE__PIXEL_SUBSAMPLING__NONE),
                UInt32(width),
                UInt32(height)
            )

            var pixels = [UInt8](repeating: 0, count: byteCount)
            var work = [UInt8](repeating: 0, count: decoder.workBufferLength)
            try pixels.withMutableWuffsSlice { pixels in
                try work.withMutableWuffsSlice { work in
                    var pixelBuffer = try wuffs_base__pixel_buffer(config: imageConfig.pixcfg, memory: pixels)
                    try decoder.decodeFrame(into: &pixelBuffer, from: &source, work: work)
                }
            }
            return Image(width: width, height: height, pixels: pixels)
        }
    }
}

/// Owns a Wuffs image decoder and frees it when it goes out of scope.
struct WuffsImageDecoder: ~Copyable {
    private let decoder: OpaquePointer

    /// Allocates a decoder for the given format.
    ///
    /// Throws ``ImageDecodingError/unsupportedFormat`` if there's no decoder for the format.
    init(fourcc: Int32) throws {
        let decoder: OpaquePointer? = switch fourcc {
        case WUFFS_BASE__FOURCC__PNG: wuffs_png__decoder__alloc_as__wuffs_base__image_decoder()
        case WUFFS_BASE__FOURCC__JPEG: wuffs_jpeg__decoder__alloc_as__wuffs_base__image_decoder()
        case WUFFS_BASE__FOURCC__GIF: wuffs_gif__decoder__alloc_as__wuffs_base__image_decoder()
        case WUFFS_BASE__FOURCC__WEBP: wuffs_webp__decoder__alloc_as__wuffs_base__image_decoder()
        case WUFFS_BASE__FOURCC__BMP: wuffs_bmp__decoder__alloc_as__wuffs_base__image_decoder()
        default: throw ImageDecodingError.unsupportedFormat
        }
        guard let decoder else { fatalError("Failed to allocate a Wuffs decoder") }
        self.decoder = decoder
    }

    deinit {
        free(UnsafeMutableRawPointer(decoder))
    }

    /// The number of bytes of scratch memory `decodeFrame` needs.
    var workBufferLength: Int {
        Int(wuffs_base__image_decoder__workbuf_len(decoder).max_incl)
    }

    /// Reads the image header, which includes the dimensions and source pixel format.
    func decodeImageConfig(from source: inout wuffs_base__io_buffer) throws -> wuffs_base__image_config {
        var config = wuffs_base__image_config()
        try check(wuffs_base__image_decoder__decode_image_config(decoder, &config, &source))
        return config
    }

    /// Decodes the next frame into a pixel buffer, replacing its contents.
    func decodeFrame(
        into buffer: inout wuffs_base__pixel_buffer,
        from source: inout wuffs_base__io_buffer,
        work: wuffs_base__slice_u8
    ) throws {
        try check(wuffs_base__image_decoder__decode_frame(
            decoder, &buffer, &source, CWUFFS_PIXEL_BLEND_SRC, work, nil))
    }
}

extension wuffs_base__pixel_buffer {
    /// Creates a pixel buffer over existing memory, with tightly packed rows.
    init(config: wuffs_base__pixel_config, memory: wuffs_base__slice_u8) throws {
        self.init()
        var config = config
        try check(wuffs_base__pixel_buffer__set_from_slice(&self, &config, memory))
    }
}

extension ContiguousBytes {
    /// Calls `body` with a Wuffs slice over these bytes.
    ///
    /// Wuffs has no read-only slice type, so `body` must only pass the slice to functions that
    /// don't write to it, such as readers.
    func withWuffsSlice<Result>(_ body: (wuffs_base__slice_u8) throws -> Result) rethrows -> Result {
        try withUnsafeBytes { bytes in
            let pointer = UnsafeMutablePointer(mutating: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self))
            return try body(wuffs_base__make_slice_u8(pointer, bytes.count))
        }
    }
}

extension Array<UInt8> {
    /// Calls `body` with a writable Wuffs slice over the array's storage.
    mutating func withMutableWuffsSlice<Result>(
        _ body: (wuffs_base__slice_u8) throws -> Result
    ) rethrows -> Result {
        try withUnsafeMutableBufferPointer { buffer in
            try body(wuffs_base__make_slice_u8(buffer.baseAddress, buffer.count))
        }
    }
}

/// Throws if a Wuffs status is anything other than OK.
///
/// With a closed input buffer, a suspension such as "$base: short read" means the file is
/// truncated, so suspensions are treated as errors too.
private func check(_ status: wuffs_base__status) throws {
    guard let message = status.repr else { return }
    throw ImageDecodingError.decodingFailed(String(cString: message))
}
