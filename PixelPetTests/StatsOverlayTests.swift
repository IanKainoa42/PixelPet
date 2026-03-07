import XCTest
import SwiftUI
@testable import PixelPet

final class StatsOverlayTests: XCTestCase {
    // Basic test to verify struct init and properties
    func testStatsOverlay_Initialization() {
        let view = StatsOverlay()
        XCTAssertNotNil(view)
    }

    func testStatRow_Initialization() {
        let row = StatRow(label: "Age", value: "2 Days")
        XCTAssertEqual(row.label, "Age")
        XCTAssertEqual(row.value, "2 Days")
    }
}
