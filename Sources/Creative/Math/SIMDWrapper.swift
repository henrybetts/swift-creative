/// A value type that wraps a SIMD value, giving it a more specific meaning.
public protocol SIMDWrapper: RawValueWrapper, Hashable, Codable, Sendable where RawValue: SIMD {}

extension SIMDWrapper {
    /// Creates a value wrapping the given SIMD value.
    public init(_ rawValue: RawValue) {
        self.init(rawValue: rawValue)
    }
}

/// Returns the lane-wise minimum of two values, matching `pointwiseMin(_:_:)` on their SIMD values.
public func pointwiseMin<T: SIMDWrapper>(_ a: T, _ b: T) -> T where T.RawValue.Scalar: FloatingPoint {
    T(rawValue: pointwiseMin(a.rawValue, b.rawValue))
}

/// Returns the lane-wise maximum of two values, matching `pointwiseMax(_:_:)` on their SIMD values.
public func pointwiseMax<T: SIMDWrapper>(_ a: T, _ b: T) -> T where T.RawValue.Scalar: FloatingPoint {
    T(rawValue: pointwiseMax(a.rawValue, b.rawValue))
}
