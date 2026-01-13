import XCTest
@testable import PixelPet

final class SecurityTests: XCTestCase {

    func testLLMConfigBaseURLIsSecure() {
        // Security Requirement: All remote connections must be over HTTPS.
        // HTTP is allowed only for localhost development servers.

        let baseURL = LLMConfig.baseURL.lowercased()

        let isLocalhost = baseURL.hasPrefix("http://localhost") || baseURL.hasPrefix("http://127.0.0.1")
        let isSecure = baseURL.hasPrefix("https://")

        XCTAssertTrue(isLocalhost || isSecure, "LLMConfig.baseURL must be secure (https) or localhost. Current value: \(LLMConfig.baseURL)")
    }
}
