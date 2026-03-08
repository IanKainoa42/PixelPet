import XCTest
import SwiftUI
@testable import PixelPet

final class StatsOverlayTests: XCTestCase {

    @MainActor
    func testStatRow() {
        // Basic instantiation test for StatRow view
        let row = StatRow(label: "Test Label", value: "Test Value")
        XCTAssertEqual(row.label, "Test Label")
        XCTAssertEqual(row.value, "Test Value")
    }
}
