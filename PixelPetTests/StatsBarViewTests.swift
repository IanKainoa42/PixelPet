import XCTest
import SwiftUI
@testable import PixelPet

final class StatsBarViewTests: XCTestCase {

    func testStatsBarView_Equality_Identical() {
        let state = StatsBarViewState(
            lives: 3,
            energy: 80,
            training: 50,
            health: 90
        )

        let view1 = StatsBarView(state: state)
        let view2 = StatsBarView(state: state)

        XCTAssertTrue(view1 == view2, "StatsBarView instances with same state should be equal")
    }

    func testStatsBarView_Equality_DifferentLives() {
        let state1 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 90)
        let state2 = StatsBarViewState(lives: 2, energy: 80, training: 50, health: 90)

        let view1 = StatsBarView(state: state1)
        let view2 = StatsBarView(state: state2)

        XCTAssertFalse(view1 == view2, "StatsBarView instances with different lives should not be equal")
    }

    func testStatsBarView_Equality_DifferentEnergy() {
        let state1 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 90)
        let state2 = StatsBarViewState(lives: 3, energy: 79, training: 50, health: 90)

        let view1 = StatsBarView(state: state1)
        let view2 = StatsBarView(state: state2)

        XCTAssertFalse(view1 == view2, "StatsBarView instances with different energy should not be equal")
    }

    func testStatsBarView_Equality_DifferentTraining() {
        let state1 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 90)
        let state2 = StatsBarViewState(lives: 3, energy: 80, training: 51, health: 90)

        let view1 = StatsBarView(state: state1)
        let view2 = StatsBarView(state: state2)

        XCTAssertFalse(view1 == view2, "StatsBarView instances with different training should not be equal")
    }

    func testStatsBarView_Equality_DifferentHealth() {
        let state1 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 90)
        let state2 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 0)

        let view1 = StatsBarView(state: state1)
        let view2 = StatsBarView(state: state2)

        XCTAssertFalse(view1 == view2, "StatsBarView instances with different health should not be equal")
    }
}
