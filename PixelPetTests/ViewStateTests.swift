import XCTest
@testable import PixelPet

final class ViewStateTests: XCTestCase {

    // MARK: - StatsBarViewState

    func testStatsBarViewStateEquality() {
        let state1 = StatsBarViewState(lives: 3, energy: 100, training: 0, health: 100)
        let state2 = StatsBarViewState(lives: 3, energy: 100, training: 0, health: 100)
        let state3 = StatsBarViewState(lives: 2, energy: 100, training: 0, health: 100)
        let state4 = StatsBarViewState(lives: 3, energy: 99, training: 0, health: 100)

        XCTAssertEqual(state1, state2, "Identical states should be equal")
        XCTAssertNotEqual(state1, state3, "States with different lives should not be equal")
        XCTAssertNotEqual(state1, state4, "States with different energy should not be equal")
    }

    // MARK: - ControlsViewState

    func testControlsViewStateEquality() {
        let now = Date()
        let state1 = ControlsViewState(
            isSleeping: false,
            feedCooldown: now,
            playCooldown: now,
            cleanCooldown: now,
            trainingCooldown: now
        )
        let state2 = ControlsViewState(
            isSleeping: false,
            feedCooldown: now,
            playCooldown: now,
            cleanCooldown: now,
            trainingCooldown: now
        )
        let state3 = ControlsViewState(
            isSleeping: true,
            feedCooldown: now,
            playCooldown: now,
            cleanCooldown: now,
            trainingCooldown: now
        )
        let state4 = ControlsViewState(
            isSleeping: false,
            feedCooldown: now.addingTimeInterval(1),
            playCooldown: now,
            cleanCooldown: now,
            trainingCooldown: now
        )

        XCTAssertEqual(state1, state2, "Identical states should be equal")
        XCTAssertNotEqual(state1, state3, "States with different isSleeping should not be equal")
        XCTAssertNotEqual(state1, state4, "States with different cooldowns should not be equal")
    }

    // MARK: - CreatureViewState

    func testCreatureViewStateEquality() {
        let state1 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let state2 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let state3 = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let state4 = CreatureViewState(
            speech: "Hello",
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        XCTAssertEqual(state1, state2, "Identical states should be equal")
        XCTAssertNotEqual(state1, state3, "States with different speech should not be equal")
        XCTAssertNotEqual(state1, state4, "States with different stage should not be equal")
    }
}
