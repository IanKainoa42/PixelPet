import XCTest
@testable import PixelPet

final class ViewStateTests: XCTestCase {

    // MARK: - StatsBarViewState Tests

    func testStatsBarViewStateEquality() {
        let state1 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 100)
        let state2 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 100)
        let state3 = StatsBarViewState(lives: 2, energy: 80, training: 50, health: 100)
        let state4 = StatsBarViewState(lives: 3, energy: 79, training: 50, health: 100)
        let state5 = StatsBarViewState(lives: 3, energy: 80, training: 51, health: 100)
        let state6 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 99)

        // Identical states should be equal
        XCTAssertEqual(state1, state2)

        // Differences in any property should make them unequal
        XCTAssertNotEqual(state1, state3, "Should differ by lives")
        XCTAssertNotEqual(state1, state4, "Should differ by energy")
        XCTAssertNotEqual(state1, state5, "Should differ by training")
        XCTAssertNotEqual(state1, state6, "Should differ by health")
    }
}
