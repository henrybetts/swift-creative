import WebGPU
@testable import Creative

/// Whether two values are within `tolerance` of each other, by Euclidean distance.
func isApproximatelyEqual<V: SIMDRepresentable>(_ a: V, _ b: V, tolerance: Float = 1e-6) -> Bool
where V.RawValue.Scalar == Float {
    let difference = a.rawValue - b.rawValue
    return (difference * difference).sum() <= tolerance * tolerance
}

/// Returns the message of the first validation error raised by `body`, or `nil` if there was none.
@MainActor
func validationError(_ body: () -> Void) -> String? {
    let device = GPUDevice.default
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
