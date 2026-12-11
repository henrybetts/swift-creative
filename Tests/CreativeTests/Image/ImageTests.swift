import Foundation
import Testing
@testable import Creative

/// Tests for image decoding. `Scripts/make-image-fixtures` generates the fixture files.
@Suite struct ImageTests {
    /// The 3x2 pattern in most fixtures: red, green, blue, then white, black, half-transparent grey.
    static let pattern: [UInt8] = [
        255, 0, 0, 255,    0, 255, 0, 255,  0, 0, 255, 255,
        255, 255, 255, 255, 0, 0, 0, 255,   128, 128, 128, 128,
    ]

    /// The pattern in formats without partial alpha, where grey is opaque.
    static let opaquePattern: [UInt8] = pattern.dropLast() + [255]

    @Test(arguments: [
        ("pattern.png", pattern),
        ("pattern-interlaced.png", pattern),
        ("pattern.webp", pattern),
        ("pattern.bmp", opaquePattern),
        // The second frame is all black, so this also checks that only the first frame is decoded.
        ("pattern.gif", opaquePattern),
    ])
    func decodeLossless(file: String, expected: [UInt8]) throws {
        let image = try Image(contentsOf: fixture(file))
        #expect(image.width == 3)
        #expect(image.height == 2)
        #expect(image.pixels == expected)
    }

    @Test func decodeJPEG() throws {
        let image = try Image(contentsOf: fixture("blocks.jpg"))
        #expect(image.width == 16)
        #expect(image.height == 8)

        // An 8x8 red block, then an 8x8 blue block. JPEG is lossy, so allow small differences.
        let red: [UInt8] = [255, 0, 0, 255]
        let blue: [UInt8] = [0, 0, 255, 255]
        let row = repeatElement(red, count: 8).flatMap { $0 } + repeatElement(blue, count: 8).flatMap { $0 }
        let expected = repeatElement(row, count: 8).flatMap { $0 }
        #expect(zip(image.pixels, expected).allSatisfy { abs(Int($0) - Int($1)) <= 4 })
    }

    @Test func decodeDataSlice() throws {
        let data = try Data([0, 0]) + Data(contentsOf: fixture("pattern.png"))
        let image = try Image(decoding: data.dropFirst(2))
        #expect(image.pixels == Self.pattern)
    }

    @Test func modifyPixels() {
        var image = Image(width: 1, height: 1, pixels: [0, 0, 0, 0])
        image.withUnsafeMutableBytes { $0[1] = 255 }
        #expect(image.pixels == [0, 255, 0, 0])
    }

    @Test func unsupportedFormat() {
        #expect(throws: ImageDecodingError.unsupportedFormat) {
            try Image(decoding: Array("hello".utf8))
        }
    }

    @Test func emptyData() {
        #expect(throws: ImageDecodingError.unsupportedFormat) {
            try Image(decoding: [UInt8]())
        }
    }

    @Test func truncatedData() throws {
        let data = try Data(contentsOf: fixture("pattern.png"))
        #expect(throws: ImageDecodingError.self) {
            try Image(decoding: data.prefix(50))
        }
    }

    @Test func tooLarge() {
        #expect(throws: ImageDecodingError.tooLarge) {
            try Image(contentsOf: fixture("oversized.png"))
        }
    }

    /// The URL of a file in the `Fixtures` folder.
    private func fixture(_ name: String) throws -> URL {
        try #require(Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "Fixtures"))
    }
}
