import XCTest
import SwiftUI
@testable import PixelPet

final class DeathOverlayTests: XCTestCase {

    @MainActor
    func testDeathOverlay_Init() {
        // Simple initialization test for DeathOverlay
        let view = DeathOverlay(isGameOver: true)
        XCTAssertTrue(view.isGameOver)

        let view2 = DeathOverlay(isGameOver: false)
        XCTAssertFalse(view2.isGameOver)
    }
}
