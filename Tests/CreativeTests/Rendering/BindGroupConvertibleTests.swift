import Testing
import WebGPU
@testable import Creative

@MainActor @Suite struct BindGroupConvertibleTests {
    struct Material: BindGroupConvertible {
        let transform = GPUUniform(AffineTransform2D.identity)
        let tint = GPUUniform(Color.red)

        static var bindGroupLayoutEntries: [BindGroupLayoutEntry] {
            [
                BindGroupLayoutEntry(binding: 0, visibility: .vertex, buffer: BufferBindingLayout(type: .uniform)),
                BindGroupLayoutEntry(binding: 1, visibility: .fragment, buffer: BufferBindingLayout(type: .uniform)),
            ]
        }

        func prepareBindGroupEntries() -> [BindGroupEntry] {
            [BindGroupEntry(binding: 0, uniform: transform), BindGroupEntry(binding: 1, uniform: tint)]
        }
    }

    @Test func makeBindGroup() throws {
        try GPUDevice.withDefault {
            let error = validationError {
                let material = Material()
                _ = material.makeBindGroup(layout: Material.makeBindGroupLayout())
            }
            #expect(error == nil)
        }
    }

    @Test func uniformEntryWritesValue() throws {
        try GPUDevice.withDefault {
            let uniform = GPUUniform(Vector2D(1, 2))
            _ = BindGroupEntry(binding: 0, uniform: uniform)
            #expect(!uniform.needsWrite)
        }
    }

    /// Returns the message of the first validation error raised by `body`, or `nil` if there was none.
    private func validationError(_ body: () -> Void) -> String? {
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
}
