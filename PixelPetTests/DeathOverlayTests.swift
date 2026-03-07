import XCTest
import SwiftUI
@testable import PixelPet

final class DeathOverlayTests: XCTestCase {
    func testDeathOverlay_Initialization_GameOver() {
        let view = DeathOverlay(isGameOver: true)
        XCTAssertTrue(view.isGameOver)
    }

    func testDeathOverlay_Initialization_NotGameOver() {
        let view = DeathOverlay(isGameOver: false)
        XCTAssertFalse(view.isGameOver)
    }
}
