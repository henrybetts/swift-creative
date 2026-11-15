import Testing
@testable import Creative

@MainActor @Suite struct GPUDeviceTests {
    struct BodyError: Error {}

    @Test func defaultIsAvailableOnlyWithinWithDefault() throws {
        let result = try GPUDevice.withDefault {
            _ = GPUDevice.default
            return 42
        }
        #expect(result == 42)
        #expect(GPUDevice._default == nil)
    }

    @Test func nestedCallReusesDefault() throws {
        try GPUDevice.withDefault {
            let outer = GPUDevice.default
            try GPUDevice.withDefault {
                #expect(GPUDevice.default === outer)
            }
            #expect(GPUDevice._default === outer)
        }
        #expect(GPUDevice._default == nil)
    }

    @Test func errorFromBodyPropagates() {
        #expect(throws: BodyError.self) {
            try GPUDevice.withDefault { throw BodyError() }
        }
        #expect(GPUDevice._default == nil)
    }
}
