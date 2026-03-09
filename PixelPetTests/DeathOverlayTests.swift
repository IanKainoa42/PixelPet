import XCTest
import SwiftUI
@testable import PixelPet

final class DeathOverlayTests: XCTestCase {
    func testDeathOverlayContentView_Equality() {
        let view1 = DeathOverlayContentView(isGameOver: false, lives: 2, onRevive: {}, onRestart: {})
        let view2 = DeathOverlayContentView(isGameOver: false, lives: 2, onRevive: {}, onRestart: {})
        XCTAssertTrue(view1 == view2)

        let view3 = DeathOverlayContentView(isGameOver: true, lives: 2, onRevive: {}, onRestart: {})
        XCTAssertFalse(view1 == view3)

        let view4 = DeathOverlayContentView(isGameOver: false, lives: 1, onRevive: {}, onRestart: {})
        XCTAssertFalse(view1 == view4)
    }
}
