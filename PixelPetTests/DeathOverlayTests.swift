import XCTest
import SwiftUI
@testable import PixelPet

final class DeathOverlayTests: XCTestCase {

    // While SwiftUI views are generally tested through ViewInspector or UI Tests,
    // this test ensures that DeathOverlay initializes cleanly with valid inputs.

    func testDeathOverlay_Initialization_GameOver() {
        let overlay = DeathOverlay(isGameOver: true)

        XCTAssertNotNil(overlay, "DeathOverlay should initialize correctly when isGameOver is true")
        XCTAssertTrue(overlay.isGameOver)
    }

    func testDeathOverlay_Initialization_NotGameOver() {
        let overlay = DeathOverlay(isGameOver: false)

        XCTAssertNotNil(overlay, "DeathOverlay should initialize correctly when isGameOver is false")
        XCTAssertFalse(overlay.isGameOver)
    }
}
