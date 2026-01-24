import XCTest
@testable import PixelPet

final class ViewStateTests: XCTestCase {

    // MARK: - StatsBarViewState Tests

    func testStatsBarViewStateEquality() {
        let state1 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 100)
        let state2 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 100)
        let state3 = StatsBarViewState(lives: 2, energy: 80, training: 50, health: 100)
        let state4 = StatsBarViewState(lives: 3, energy: 81, training: 50, health: 100)
        let state5 = StatsBarViewState(lives: 3, energy: 80, training: 51, health: 100)
        let state6 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 99)

        XCTAssertEqual(state1, state2, "Identical states should be equal")
        XCTAssertNotEqual(state1, state3, "Different lives should be unequal")
        XCTAssertNotEqual(state1, state4, "Different energy should be unequal")
        XCTAssertNotEqual(state1, state5, "Different training should be unequal")
        XCTAssertNotEqual(state1, state6, "Different health should be unequal")
    }
}
