import XCTest
@testable import PixelPet

final class StatsOverlayTests: XCTestCase {

    func testStatRowInitialization() {
        let label = "Hunger"
        let value = "80%"

        let row = StatRow(label: label, value: value)

        XCTAssertEqual(row.label, label)
        XCTAssertEqual(row.value, value)
    }
}
