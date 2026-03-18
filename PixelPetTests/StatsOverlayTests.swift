import XCTest
import SwiftUI
@testable import PixelPet

final class StatsOverlayTests: XCTestCase {

    func testStatRow_Initialization() {
        let label = "TestLabel"
        let value = "TestValue"
        let row = StatRow(label: label, value: value)

        XCTAssertEqual(row.label, label, "StatRow should assign the label property correctly")
        XCTAssertEqual(row.value, value, "StatRow should assign the value property correctly")
    }
}
