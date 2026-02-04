import XCTest
import SwiftUI
@testable import PixelPet

final class MenuOverlayTests: XCTestCase {

    func testMenuContentViewEquatable() {
        // Given
        // Create two instances with different closures.
        // Since closures are reference types and created anew, they are technically different.
        // However, our optimization is to treat them as equal (static content).

        let view1 = MenuContentView(
            onStats: {},
            onChat: {},
            onSave: {},
            onRestart: {},
            onClose: {}
        )

        let view2 = MenuContentView(
            onStats: { print("stats") },
            onChat: { print("chat") },
            onSave: { print("save") },
            onRestart: { print("restart") },
            onClose: { print("close") }
        )

        // When
        // Check equality using the custom == implementation
        // Note: We call the static operator directly to verify logic without SwiftUI runtime
        let areEqual = (view1 == view2)

        // Then
        // They should be equal because MenuContentView.== always returns true
        XCTAssertTrue(areEqual, "MenuContentView instances should be equal regardless of closure content, as the UI is static")
    }
}
