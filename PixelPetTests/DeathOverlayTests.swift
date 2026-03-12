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
            onRevive: {},
            onRestart: {}
        )

        let view3 = DeathOverlayContentView(
            isGameOver: false,
            lives: 1,
            onRevive: {},
            onRestart: {}
        )

        XCTAssertEqual(view1, view2)
        XCTAssertNotEqual(view1, view3)
    }
}
