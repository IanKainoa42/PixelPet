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

    func testDeathOverlayContentView_Equatable() {
        let view1 = DeathOverlayContentView(
            isGameOver: true,
            lives: 0,
            onRevive: {},
            onRestart: {}
        )

        let view2 = DeathOverlayContentView(
            isGameOver: true,
            lives: 0,
            onRevive: { print("revive") },
            onRestart: { print("restart") }
        )

        XCTAssertTrue(view1 == view2, "DeathOverlayContentView instances with same state should be equal regardless of closures")

        let view3 = DeathOverlayContentView(
            isGameOver: false,
            lives: 0,
            onRevive: {},
            onRestart: {}
        )

        XCTAssertFalse(view1 == view3, "Different isGameOver should not be equal")
    }
}
