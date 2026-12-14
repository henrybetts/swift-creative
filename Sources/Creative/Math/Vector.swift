// Generated from Vector.swift.gyb - do not edit directly. Run Scripts/gyb to regenerate.

/// A 2D vector.
public struct Vector2D: SIMDWrapper, Interpolatable, BitwiseCopyable {
    /// The underlying SIMD value.
    public var rawValue: SIMD2<Float>

    /// Creates a vector from a SIMD value.
    public init(rawValue: SIMD2<Float>) {
        self.rawValue = rawValue
    }

    /// Creates a vector with the given components.
    public init(_ x: Float, _ y: Float) {
        self.init(rawValue: SIMD2<Float>(x, y))
    }

    /// Creates a vector with the given components.
    public init(x: Float, y: Float) {
        self.init(rawValue: SIMD2<Float>(x, y))
    }

    /// The x component.
    public var x: Float {
        get { rawValue.x }
        set { rawValue.x = newValue }
    }

    /// The y component.
    public var y: Float {
        get { rawValue.y }
        set { rawValue.y = newValue }
    }
}

extension Vector2D {
    /// A vector with all components set to one.
    public static let one = Vector2D(rawValue: .one)

    /// The squared length of the vector. Cheaper than `length` when only comparing lengths.
    public var lengthSquared: Float {
        dot(self)
    }

    /// The length (magnitude) of the vector.
    public var length: Float {
        lengthSquared.squareRoot()
    }

    /// The vector scaled to a length of one, or `.zero` if the vector has zero length.
    public var normalized: Vector2D {
        let length = length
        return length > 0 ? self / length : .zero
    }

    /// Scales the vector to a length of one, or sets it to `.zero` if it has zero length.
    public mutating func normalize() {
        self = normalized
    }

    /// The dot product of this vector and `other`.
    public func dot(_ other: Vector2D) -> Float {
        (rawValue * other.rawValue).sum()
    }
}

extension Vector2D: AdditiveArithmetic {
    /// A vector with all components set to zero.
    public static let zero = Vector2D(rawValue: .zero)

    public static func + (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(rawValue: lhs.rawValue + rhs.rawValue)
    }

    public static func - (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(rawValue: lhs.rawValue - rhs.rawValue)
    }

    public static func += (lhs: inout Vector2D, rhs: Vector2D) {
        lhs.rawValue += rhs.rawValue
    }

    public static func -= (lhs: inout Vector2D, rhs: Vector2D) {
        lhs.rawValue -= rhs.rawValue
    }
}

extension Vector2D {
    /// Negates each component.
    public static prefix func - (vector: Vector2D) -> Vector2D {
        Vector2D(rawValue: -vector.rawValue)
    }

    /// Multiplies each component by a scalar.
    public static func * (lhs: Vector2D, rhs: Float) -> Vector2D {
        Vector2D(rawValue: lhs.rawValue * rhs)
    }

    /// Multiplies each component by a scalar.
    public static func * (lhs: Float, rhs: Vector2D) -> Vector2D {
        Vector2D(rawValue: lhs * rhs.rawValue)
    }

    /// Divides each component by a scalar.
    public static func / (lhs: Vector2D, rhs: Float) -> Vector2D {
        Vector2D(rawValue: lhs.rawValue / rhs)
    }

    /// Multiplies corresponding components.
    public static func * (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(rawValue: lhs.rawValue * rhs.rawValue)
    }

    /// Divides corresponding components.
    public static func / (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(rawValue: lhs.rawValue / rhs.rawValue)
    }

    public static func *= (lhs: inout Vector2D, rhs: Float) {
        lhs.rawValue *= rhs
    }

    public static func /= (lhs: inout Vector2D, rhs: Float) {
        lhs.rawValue /= rhs
    }

    public static func *= (lhs: inout Vector2D, rhs: Vector2D) {
        lhs.rawValue *= rhs.rawValue
    }

    public static func /= (lhs: inout Vector2D, rhs: Vector2D) {
        lhs.rawValue /= rhs.rawValue
    }
}

extension Vector2D {
    /// Returns a random vector with each component chosen independently from `range`.
    ///
    /// Normalizing the result doesn't give a uniformly random direction; use `random(length:)` for that.
    public static func random(in range: ClosedRange<Float>) -> Vector2D {
        var generator = SystemRandomNumberGenerator()
        return random(in: range, using: &generator)
    }

    /// Returns a random vector with each component chosen independently from `range`, using `generator`.
    public static func random(in range: ClosedRange<Float>, using generator: inout some RandomNumberGenerator) -> Vector2D {
        Vector2D(rawValue: .random(in: range, using: &generator))
    }

    /// Returns a random vector with each component chosen from its own range.
    public static func random(x: ClosedRange<Float>, y: ClosedRange<Float>) -> Vector2D {
        var generator = SystemRandomNumberGenerator()
        return random(x: x, y: y, using: &generator)
    }

    /// Returns a random vector with each component chosen from its own range, using `generator`.
    public static func random(
        x: ClosedRange<Float>, y: ClosedRange<Float>,
        using generator: inout some RandomNumberGenerator
    ) -> Vector2D {
        Vector2D(.random(in: x, using: &generator), .random(in: y, using: &generator))
    }

    /// Returns a vector of the given length in a random direction, uniformly distributed over all directions.
    public static func random(length: Float) -> Vector2D {
        var generator = SystemRandomNumberGenerator()
        return random(length: length, using: &generator)
    }

    /// Returns a vector of the given length in a random direction, uniformly distributed over all directions, using
    /// `generator`.
    public static func random(length: Float, using generator: inout some RandomNumberGenerator) -> Vector2D {
        let angle = Angle.random(in: .zero ..< .fullTurn, using: &generator)
        return Vector2D(cos(angle), sin(angle)) * length
    }

    /// Returns a vector in a random direction, with a length chosen uniformly from `length`.
    public static func random(length: ClosedRange<Float>) -> Vector2D {
        var generator = SystemRandomNumberGenerator()
        return random(length: length, using: &generator)
    }

    /// Returns a vector in a random direction, with a length chosen uniformly from `length`, using `generator`.
    public static func random(length: ClosedRange<Float>, using generator: inout some RandomNumberGenerator) -> Vector2D {
        let length = Float.random(in: length, using: &generator)
        return random(length: length, using: &generator)
    }
}

extension Vector2D: CustomStringConvertible, CustomDebugStringConvertible {
    /// A user-presentable description, e.g. `(1, 2)`.
    public var description: String {
        "(\(x.displayDescription), \(y.displayDescription))"
    }

    /// A description that constructs the same vector as Swift code, e.g. `Vector2D(x: 1.0, y: 2.0)`.
    public var debugDescription: String {
        "Vector2D(x: \(x), y: \(y))"
    }
}

/// A 3D vector.
public struct Vector3D: SIMDWrapper, Interpolatable, BitwiseCopyable {
    /// The underlying SIMD value.
    public var rawValue: SIMD3<Float>

    /// Creates a vector from a SIMD value.
    public init(rawValue: SIMD3<Float>) {
        self.rawValue = rawValue
    }

    /// Creates a vector with the given components.
    public init(_ x: Float, _ y: Float, _ z: Float) {
        self.init(rawValue: SIMD3<Float>(x, y, z))
    }

    /// Creates a vector with the given components.
    public init(x: Float, y: Float, z: Float) {
        self.init(rawValue: SIMD3<Float>(x, y, z))
    }

    /// Creates a vector from a 2D vector and a z component.
    public init(_ xy: Vector2D, _ z: Float) {
        self.init(rawValue: SIMD3<Float>(xy.rawValue, z))
    }

    /// The x component.
    public var x: Float {
        get { rawValue.x }
        set { rawValue.x = newValue }
    }

    /// The y component.
    public var y: Float {
        get { rawValue.y }
        set { rawValue.y = newValue }
    }

    /// The z component.
    public var z: Float {
        get { rawValue.z }
        set { rawValue.z = newValue }
    }
}

extension Vector3D {
    /// A vector with all components set to one.
    public static let one = Vector3D(rawValue: .one)

    /// The x and y components.
    public var xy: Vector2D {
        Vector2D(x, y)
    }

    /// The squared length of the vector. Cheaper than `length` when only comparing lengths.
    public var lengthSquared: Float {
        dot(self)
    }

    /// The length (magnitude) of the vector.
    public var length: Float {
        lengthSquared.squareRoot()
    }

    /// The vector scaled to a length of one, or `.zero` if the vector has zero length.
    public var normalized: Vector3D {
        let length = length
        return length > 0 ? self / length : .zero
    }

    /// Scales the vector to a length of one, or sets it to `.zero` if it has zero length.
    public mutating func normalize() {
        self = normalized
    }

    /// The dot product of this vector and `other`.
    public func dot(_ other: Vector3D) -> Float {
        (rawValue * other.rawValue).sum()
    }

    /// The cross product of this vector and `other`.
    public func cross(_ other: Vector3D) -> Vector3D {
        Vector3D(
            y * other.z - z * other.y,
            z * other.x - x * other.z,
            x * other.y - y * other.x
        )
    }
}

extension Vector3D: AdditiveArithmetic {
    /// A vector with all components set to zero.
    public static let zero = Vector3D(rawValue: .zero)

    public static func + (lhs: Vector3D, rhs: Vector3D) -> Vector3D {
        Vector3D(rawValue: lhs.rawValue + rhs.rawValue)
    }

    public static func - (lhs: Vector3D, rhs: Vector3D) -> Vector3D {
        Vector3D(rawValue: lhs.rawValue - rhs.rawValue)
    }

    public static func += (lhs: inout Vector3D, rhs: Vector3D) {
        lhs.rawValue += rhs.rawValue
    }

    public static func -= (lhs: inout Vector3D, rhs: Vector3D) {
        lhs.rawValue -= rhs.rawValue
    }
}

extension Vector3D {
    /// Negates each component.
    public static prefix func - (vector: Vector3D) -> Vector3D {
        Vector3D(rawValue: -vector.rawValue)
    }

    /// Multiplies each component by a scalar.
    public static func * (lhs: Vector3D, rhs: Float) -> Vector3D {
        Vector3D(rawValue: lhs.rawValue * rhs)
    }

    /// Multiplies each component by a scalar.
    public static func * (lhs: Float, rhs: Vector3D) -> Vector3D {
        Vector3D(rawValue: lhs * rhs.rawValue)
    }

    /// Divides each component by a scalar.
    public static func / (lhs: Vector3D, rhs: Float) -> Vector3D {
        Vector3D(rawValue: lhs.rawValue / rhs)
    }

    /// Multiplies corresponding components.
    public static func * (lhs: Vector3D, rhs: Vector3D) -> Vector3D {
        Vector3D(rawValue: lhs.rawValue * rhs.rawValue)
    }

    /// Divides corresponding components.
    public static func / (lhs: Vector3D, rhs: Vector3D) -> Vector3D {
        Vector3D(rawValue: lhs.rawValue / rhs.rawValue)
    }

    public static func *= (lhs: inout Vector3D, rhs: Float) {
        lhs.rawValue *= rhs
    }

    public static func /= (lhs: inout Vector3D, rhs: Float) {
        lhs.rawValue /= rhs
    }

    public static func *= (lhs: inout Vector3D, rhs: Vector3D) {
        lhs.rawValue *= rhs.rawValue
    }

    public static func /= (lhs: inout Vector3D, rhs: Vector3D) {
        lhs.rawValue /= rhs.rawValue
    }
}

extension Vector3D {
    /// Returns a random vector with each component chosen independently from `range`.
    ///
    /// Normalizing the result doesn't give a uniformly random direction; use `random(length:)` for that.
    public static func random(in range: ClosedRange<Float>) -> Vector3D {
        var generator = SystemRandomNumberGenerator()
        return random(in: range, using: &generator)
    }

    /// Returns a random vector with each component chosen independently from `range`, using `generator`.
    public static func random(in range: ClosedRange<Float>, using generator: inout some RandomNumberGenerator) -> Vector3D {
        Vector3D(rawValue: .random(in: range, using: &generator))
    }

    /// Returns a random vector with each component chosen from its own range.
    public static func random(x: ClosedRange<Float>, y: ClosedRange<Float>, z: ClosedRange<Float>) -> Vector3D {
        var generator = SystemRandomNumberGenerator()
        return random(x: x, y: y, z: z, using: &generator)
    }

    /// Returns a random vector with each component chosen from its own range, using `generator`.
    public static func random(
        x: ClosedRange<Float>, y: ClosedRange<Float>, z: ClosedRange<Float>,
        using generator: inout some RandomNumberGenerator
    ) -> Vector3D {
        Vector3D(.random(in: x, using: &generator), .random(in: y, using: &generator), .random(in: z, using: &generator))
    }

    /// Returns a vector of the given length in a random direction, uniformly distributed over all directions.
    public static func random(length: Float) -> Vector3D {
        var generator = SystemRandomNumberGenerator()
        return random(length: length, using: &generator)
    }

    /// Returns a vector of the given length in a random direction, uniformly distributed over all directions, using
    /// `generator`.
    public static func random(length: Float, using generator: inout some RandomNumberGenerator) -> Vector3D {
        // A uniform z gives a uniform distribution over the sphere (Archimedes' hat-box theorem).
        let z = Float.random(in: -1...1, using: &generator)
        let angle = Angle.random(in: .zero ..< .fullTurn, using: &generator)
        let radius = (1 - z * z).squareRoot()
        return Vector3D(radius * cos(angle), radius * sin(angle), z) * length
    }

    /// Returns a vector in a random direction, with a length chosen uniformly from `length`.
    public static func random(length: ClosedRange<Float>) -> Vector3D {
        var generator = SystemRandomNumberGenerator()
        return random(length: length, using: &generator)
    }

    /// Returns a vector in a random direction, with a length chosen uniformly from `length`, using `generator`.
    public static func random(length: ClosedRange<Float>, using generator: inout some RandomNumberGenerator) -> Vector3D {
        let length = Float.random(in: length, using: &generator)
        return random(length: length, using: &generator)
    }
}

extension Vector3D: CustomStringConvertible, CustomDebugStringConvertible {
    /// A user-presentable description, e.g. `(1, 2, 3)`.
    public var description: String {
        "(\(x.displayDescription), \(y.displayDescription), \(z.displayDescription))"
    }

    /// A description that constructs the same vector as Swift code, e.g. `Vector3D(x: 1.0, y: 2.0, z: 3.0)`.
    public var debugDescription: String {
        "Vector3D(x: \(x), y: \(y), z: \(z))"
    }
}

/// A 4D vector.
public struct Vector4D: SIMDWrapper, Interpolatable, BitwiseCopyable {
    /// The underlying SIMD value.
    public var rawValue: SIMD4<Float>

    /// Creates a vector from a SIMD value.
    public init(rawValue: SIMD4<Float>) {
        self.rawValue = rawValue
    }

    /// Creates a vector with the given components.
    public init(_ x: Float, _ y: Float, _ z: Float, _ w: Float) {
        self.init(rawValue: SIMD4<Float>(x, y, z, w))
    }

    /// Creates a vector with the given components.
    public init(x: Float, y: Float, z: Float, w: Float) {
        self.init(rawValue: SIMD4<Float>(x, y, z, w))
    }

    /// Creates a vector from a 3D vector and a w component.
    public init(_ xyz: Vector3D, _ w: Float) {
        self.init(rawValue: SIMD4<Float>(xyz.rawValue, w))
    }

    /// The x component.
    public var x: Float {
        get { rawValue.x }
        set { rawValue.x = newValue }
    }

    /// The y component.
    public var y: Float {
        get { rawValue.y }
        set { rawValue.y = newValue }
    }

    /// The z component.
    public var z: Float {
        get { rawValue.z }
        set { rawValue.z = newValue }
    }

    /// The w component.
    public var w: Float {
        get { rawValue.w }
        set { rawValue.w = newValue }
    }
}

extension Vector4D {
    /// A vector with all components set to one.
    public static let one = Vector4D(rawValue: .one)

    /// The x, y and z components.
    public var xyz: Vector3D {
        Vector3D(x, y, z)
    }

    /// The squared length of the vector. Cheaper than `length` when only comparing lengths.
    public var lengthSquared: Float {
        dot(self)
    }

    /// The length (magnitude) of the vector.
    public var length: Float {
        lengthSquared.squareRoot()
    }

    /// The vector scaled to a length of one, or `.zero` if the vector has zero length.
    public var normalized: Vector4D {
        let length = length
        return length > 0 ? self / length : .zero
    }

    /// Scales the vector to a length of one, or sets it to `.zero` if it has zero length.
    public mutating func normalize() {
        self = normalized
    }

    /// The dot product of this vector and `other`.
    public func dot(_ other: Vector4D) -> Float {
        (rawValue * other.rawValue).sum()
    }
}

extension Vector4D: AdditiveArithmetic {
    /// A vector with all components set to zero.
    public static let zero = Vector4D(rawValue: .zero)

    public static func + (lhs: Vector4D, rhs: Vector4D) -> Vector4D {
        Vector4D(rawValue: lhs.rawValue + rhs.rawValue)
    }

    public static func - (lhs: Vector4D, rhs: Vector4D) -> Vector4D {
        Vector4D(rawValue: lhs.rawValue - rhs.rawValue)
    }

    public static func += (lhs: inout Vector4D, rhs: Vector4D) {
        lhs.rawValue += rhs.rawValue
    }

    public static func -= (lhs: inout Vector4D, rhs: Vector4D) {
        lhs.rawValue -= rhs.rawValue
    }
}

extension Vector4D {
    /// Negates each component.
    public static prefix func - (vector: Vector4D) -> Vector4D {
        Vector4D(rawValue: -vector.rawValue)
    }

    /// Multiplies each component by a scalar.
    public static func * (lhs: Vector4D, rhs: Float) -> Vector4D {
        Vector4D(rawValue: lhs.rawValue * rhs)
    }

    /// Multiplies each component by a scalar.
    public static func * (lhs: Float, rhs: Vector4D) -> Vector4D {
        Vector4D(rawValue: lhs * rhs.rawValue)
    }

    /// Divides each component by a scalar.
    public static func / (lhs: Vector4D, rhs: Float) -> Vector4D {
        Vector4D(rawValue: lhs.rawValue / rhs)
    }

    /// Multiplies corresponding components.
    public static func * (lhs: Vector4D, rhs: Vector4D) -> Vector4D {
        Vector4D(rawValue: lhs.rawValue * rhs.rawValue)
    }

    /// Divides corresponding components.
    public static func / (lhs: Vector4D, rhs: Vector4D) -> Vector4D {
        Vector4D(rawValue: lhs.rawValue / rhs.rawValue)
    }

    public static func *= (lhs: inout Vector4D, rhs: Float) {
        lhs.rawValue *= rhs
    }

    public static func /= (lhs: inout Vector4D, rhs: Float) {
        lhs.rawValue /= rhs
    }

    public static func *= (lhs: inout Vector4D, rhs: Vector4D) {
        lhs.rawValue *= rhs.rawValue
    }

    public static func /= (lhs: inout Vector4D, rhs: Vector4D) {
        lhs.rawValue /= rhs.rawValue
    }
}

extension Vector4D {
    /// Returns a random vector with each component chosen independently from `range`.
    ///
    /// Normalizing the result doesn't give a uniformly random direction; use `random(length:)` for that.
    public static func random(in range: ClosedRange<Float>) -> Vector4D {
        var generator = SystemRandomNumberGenerator()
        return random(in: range, using: &generator)
    }

    /// Returns a random vector with each component chosen independently from `range`, using `generator`.
    public static func random(in range: ClosedRange<Float>, using generator: inout some RandomNumberGenerator) -> Vector4D {
        Vector4D(rawValue: .random(in: range, using: &generator))
    }

    /// Returns a random vector with each component chosen from its own range.
    public static func random(x: ClosedRange<Float>, y: ClosedRange<Float>, z: ClosedRange<Float>, w: ClosedRange<Float>) -> Vector4D {
        var generator = SystemRandomNumberGenerator()
        return random(x: x, y: y, z: z, w: w, using: &generator)
    }

    /// Returns a random vector with each component chosen from its own range, using `generator`.
    public static func random(
        x: ClosedRange<Float>, y: ClosedRange<Float>, z: ClosedRange<Float>, w: ClosedRange<Float>,
        using generator: inout some RandomNumberGenerator
    ) -> Vector4D {
        Vector4D(.random(in: x, using: &generator), .random(in: y, using: &generator), .random(in: z, using: &generator), .random(in: w, using: &generator))
    }
}

extension Vector4D: CustomStringConvertible, CustomDebugStringConvertible {
    /// A user-presentable description, e.g. `(1, 2, 3, 4)`.
    public var description: String {
        "(\(x.displayDescription), \(y.displayDescription), \(z.displayDescription), \(w.displayDescription))"
    }

    /// A description that constructs the same vector as Swift code, e.g. `Vector4D(x: 1.0, y: 2.0, z: 3.0, w: 4.0)`.
    public var debugDescription: String {
        "Vector4D(x: \(x), y: \(y), z: \(z), w: \(w))"
    }
}
