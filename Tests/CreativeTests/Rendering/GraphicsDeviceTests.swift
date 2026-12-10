import Testing
@testable import Creative

@MainActor @Suite struct GraphicsDeviceTests {
    struct BodyError: Error {}

    @Test func defaultIsAvailableOnlyWithinWithDefault() throws {
        let result = try GraphicsDevice.withDefault {
            _ = GraphicsDevice.default
            return 42
        }
        #expect(result == 42)
        #expect(GraphicsDevice._default == nil)
    }

    @Test func nestedCallReusesDefault() throws {
        try GraphicsDevice.withDefault {
            let outer = GraphicsDevice.default
            try GraphicsDevice.withDefault {
                #expect(GraphicsDevice.default === outer)
            }
            #expect(GraphicsDevice._default === outer)
        }
        #expect(GraphicsDevice._default == nil)
    }

    @Test func errorFromBodyPropagates() {
        #expect(throws: BodyError.self) {
            try GraphicsDevice.withDefault { throw BodyError() }
        }
        #expect(GraphicsDevice._default == nil)
    }
}
