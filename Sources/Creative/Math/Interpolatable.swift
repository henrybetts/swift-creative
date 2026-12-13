/// A type whose values can be linearly interpolated.
public protocol Interpolatable {
    /// Returns the value a fraction `amount` of the way from this value to `other`.
    ///
    /// `amount` isn't clamped, so values outside `0...1` extrapolate.
    func interpolated(towards other: Self, by amount: Float) -> Self
}

extension Interpolatable where Self: RawValueWrapper, RawValue: Interpolatable {
    /// Returns the value a fraction `amount` of the way from this value to `other`, interpolating the raw values.
    ///
    /// `amount` isn't clamped, so values outside `0...1` extrapolate.
    public func interpolated(towards other: Self, by amount: Float) -> Self {
        Self(rawValue: rawValue.interpolated(towards: other.rawValue, by: amount))
    }
}

extension Float: Interpolatable {
    public func interpolated(towards other: Float, by amount: Float) -> Float {
        // Unlike `self + (other - self) * amount`, this returns exactly `other` when `amount` is 1.
        (1 - amount) * self + amount * other
    }
}

extension SIMD2: Interpolatable where Scalar == Float {
    public func interpolated(towards other: SIMD2<Float>, by amount: Float) -> SIMD2<Float> {
        (1 - amount) * self + amount * other
    }
}

extension SIMD3: Interpolatable where Scalar == Float {
    public func interpolated(towards other: SIMD3<Float>, by amount: Float) -> SIMD3<Float> {
        (1 - amount) * self + amount * other
    }
}

extension SIMD4: Interpolatable where Scalar == Float {
    public func interpolated(towards other: SIMD4<Float>, by amount: Float) -> SIMD4<Float> {
        (1 - amount) * self + amount * other
    }
}
