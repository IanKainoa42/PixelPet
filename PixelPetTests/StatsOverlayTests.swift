import XCTest
import SwiftUI
@testable import PixelPet

final class StatsOverlayTests: XCTestCase {

    // Test that the overlay initializes properly
    @MainActor
    func testStatsOverlay_Initialization() {
        let overlay = StatsOverlay()
        XCTAssertNotNil(overlay)
    }
}
