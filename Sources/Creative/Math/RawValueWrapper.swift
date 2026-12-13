/// A type that wraps a raw value to give it a more specific meaning.
///
/// Unlike `RawRepresentable`, every raw value produces a valid wrapper. Conforming types that are `Codable` are
/// encoded as their raw value, e.g. `[1, 2]` rather than `{"rawValue": [1, 2]}`.
public protocol RawValueWrapper: RawRepresentable {
    /// Creates a value wrapping the given raw value.
    init(rawValue: RawValue)
}

extension RawValueWrapper where Self: Decodable, RawValue: Decodable {
    public init(from decoder: any Decoder) throws {
        self.init(rawValue: try RawValue(from: decoder))
    }
}

extension RawValueWrapper where Self: Encodable, RawValue: Encodable {
    public func encode(to encoder: any Encoder) throws {
        try rawValue.encode(to: encoder)
    }
}
