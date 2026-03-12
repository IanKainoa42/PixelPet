import XCTest
@testable import PixelPet

final class StatsOverlayTests: XCTestCase {

    // Test basic StatRow initialization
    func testStatRow_Initialization() {
        let row = StatRow(label: "Hunger", value: "85%")

        XCTAssertEqual(row.label, "Hunger")
        XCTAssertEqual(row.value, "85%")
    }
}
