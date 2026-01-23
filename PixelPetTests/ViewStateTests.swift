import XCTest
@testable import PixelPet

final class ViewStateTests: XCTestCase {

    // MARK: - StatsBarViewState Tests

    func testStatsBarViewState_Equality() {
        let state1 = StatsBarViewState(lives: 3, energy: 100, training: 50, health: 80)
        let state2 = StatsBarViewState(lives: 3, energy: 100, training: 50, health: 80)
        let state3 = StatsBarViewState(lives: 2, energy: 100, training: 50, health: 80)
        let state4 = StatsBarViewState(lives: 3, energy: 90, training: 50, health: 80)

        XCTAssertEqual(state1, state2)
        XCTAssertNotEqual(state1, state3)
        XCTAssertNotEqual(state1, state4)
    }

    // MARK: - ControlsViewState Tests

    func testControlsViewState_Equality() {
        let date = Date()
        let state1 = ControlsViewState(
            isSleeping: false,
            feedCooldown: date,
            playCooldown: date,
            cleanCooldown: date,
            trainingCooldown: date
        )
        let state2 = ControlsViewState(
            isSleeping: false,
            feedCooldown: date,
            playCooldown: date,
            cleanCooldown: date,
            trainingCooldown: date
        )
        let state3 = ControlsViewState(
            isSleeping: true, // Different
            feedCooldown: date,
            playCooldown: date,
            cleanCooldown: date,
            trainingCooldown: date
        )
        let state4 = ControlsViewState(
            isSleeping: false,
            feedCooldown: date.addingTimeInterval(1), // Different
            playCooldown: date,
            cleanCooldown: date,
            trainingCooldown: date
        )

        XCTAssertEqual(state1, state2)
        XCTAssertNotEqual(state1, state3)
        XCTAssertNotEqual(state1, state4)
    }

    // MARK: - CreatureViewState Tests

    func testCreatureViewState_Equality() {
        let state1 = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let state2 = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let state3 = CreatureViewState(
            speech: "Bye", // Different
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let state4 = CreatureViewState(
            speech: "Hi",
            stage: .child, // Different
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        XCTAssertEqual(state1, state2)
        XCTAssertNotEqual(state1, state3)
        XCTAssertNotEqual(state1, state4)
    }
}
