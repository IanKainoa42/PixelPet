import XCTest
@testable import PixelPet

final class SecurityTests: XCTestCase {

    func testLLMConfigTransportSecurity() {
        // Enforce HTTPS for all remote connections.
        // HTTP is permitted ONLY for localhost.

        let urlString = LLMConfig.baseURL.lowercased()
        let isLocalhost = urlString.contains("localhost") || urlString.contains("127.0.0.1")
        let isHTTPS = urlString.hasPrefix("https://")

        if !isLocalhost {
            XCTAssertTrue(isHTTPS, "Remote LLM connections must use HTTPS. Found: \(LLMConfig.baseURL)")
        } else {
             // Localhost can be HTTP or HTTPS, but we verify it's one of them and logically valid
             XCTAssertTrue(urlString.hasPrefix("http://") || urlString.hasPrefix("https://"), "Localhost URL must start with http:// or https://")
        }
    }
}
