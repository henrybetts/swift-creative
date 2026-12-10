internal import Clibtess2

/// Triangulates the region enclosed by closed contours, using libtess2 and the nonzero fill rule.
///
/// Contours may wind in either direction, overlap, and self-intersect. Output triangles wind counterclockwise, though
/// some may have zero area. The output vertices may differ from the input, since duplicates are merged and
/// intersections add new vertices.
///
/// - Returns: The output vertices, and three indices into them per triangle. Both are empty if the contours enclose
///   no area or tessellation fails.
func tessellate(_ contours: [[Point2D]]) -> (vertices: [Point2D], indices: [UInt32]) {
    guard let tess = tessNewTess(nil) else { return ([], []) }
    defer { tessDeleteTess(tess) }

    for contour in contours {
        contour.withUnsafeBytes { bytes in
            tessAddContour(tess, 2, bytes.baseAddress, Int32(MemoryLayout<Point2D>.stride), Int32(contour.count))
        }
    }

    var normal: [TESSreal] = [0, 0, 1]
    let succeeded = tessTesselate(
        tess,
        Int32(TESS_WINDING_NONZERO.rawValue),
        Int32(TESS_POLYGONS.rawValue),
        3,
        2,
        &normal
    )
    guard succeeded == 1 else { return ([], []) }

    let coordinates = UnsafeBufferPointer(start: tessGetVertices(tess), count: Int(tessGetVertexCount(tess)) * 2)
    let vertices = stride(from: 0, to: coordinates.count, by: 2).map { Point2D(coordinates[$0], coordinates[$0 + 1]) }

    let elements = UnsafeBufferPointer(start: tessGetElements(tess), count: Int(tessGetElementCount(tess)) * 3)
    let indices = elements.map { UInt32($0) }

    return (vertices, indices)
}
