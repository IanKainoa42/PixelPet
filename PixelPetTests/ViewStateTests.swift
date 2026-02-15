import XCTest
import SwiftUI
@testable import PixelPet

final class ViewStateTests: XCTestCase {

    // MARK: - ControlsViewState Tests

    func testControlsViewState_Equality() {
        let date1 = Date(timeIntervalSince1970: 1000)
        let date2 = Date(timeIntervalSince1970: 2000)

        let state1 = ControlsViewState(
            isSleeping: false,
            feedCooldown: date1,
            playCooldown: date1,
            cleanCooldown: date1,
            trainingCooldown: date1,
            disciplineCooldown: date1
        )

        // Identical
        let state2 = ControlsViewState(
            isSleeping: false,
            feedCooldown: date1,
            playCooldown: date1,
            cleanCooldown: date1,
            trainingCooldown: date1,
            disciplineCooldown: date1
        )
        XCTAssertEqual(state1, state2)

        // Different isSleeping
        let state3 = ControlsViewState(
            isSleeping: true,
            feedCooldown: date1,
            playCooldown: date1,
            cleanCooldown: date1,
            trainingCooldown: date1,
            disciplineCooldown: date1
        )
        XCTAssertNotEqual(state1, state3)

        // Different cooldown
        let state4 = ControlsViewState(
            isSleeping: false,
            feedCooldown: date2,
            playCooldown: date1,
            cleanCooldown: date1,
            trainingCooldown: date1,
            disciplineCooldown: date1
        )
        XCTAssertNotEqual(state1, state4)

        // Different discipline cooldown
        let state5 = ControlsViewState(
            isSleeping: false,
            feedCooldown: date1,
            playCooldown: date1,
            cleanCooldown: date1,
            trainingCooldown: date1,
            disciplineCooldown: date2
        )
        XCTAssertNotEqual(state1, state5)
    }

    // MARK: - CreatureViewState Tests

    func testCreatureViewState_Equality() {
        let state1 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        // Identical
        let state2 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        XCTAssertEqual(state1, state2)

        // Different speech
        let state3 = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        XCTAssertNotEqual(state1, state3)

        // Different stage
        let state4 = CreatureViewState(
            speech: "Hello",
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        XCTAssertNotEqual(state1, state4)

        // Different mood
        let state5 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .sad,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        XCTAssertNotEqual(state1, state5)

        // Different flags
        let state6 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: true,
            isDead: false,
            isSick: false
        )
        XCTAssertNotEqual(state1, state6)
    }

    // MARK: - StatusIndicatorsViewState Tests

    func testStatusIndicatorsViewState_Equality() {
        let state1 = StatusIndicatorsViewState(
            needsHungryIndicator: false,
            needsSleepyIndicator: false,
            needsDirtyIndicator: false,
            needsSickIndicator: false
        )

        // Identical
        let state2 = StatusIndicatorsViewState(
            needsHungryIndicator: false,
            needsSleepyIndicator: false,
            needsDirtyIndicator: false,
            needsSickIndicator: false
        )
        XCTAssertEqual(state1, state2)

        // Different hunger
        let state3 = StatusIndicatorsViewState(
            needsHungryIndicator: true,
            needsSleepyIndicator: false,
            needsDirtyIndicator: false,
            needsSickIndicator: false
        )
        XCTAssertNotEqual(state1, state3)

        // Different sleep
        let state4 = StatusIndicatorsViewState(
            needsHungryIndicator: false,
            needsSleepyIndicator: true,
            needsDirtyIndicator: false,
            needsSickIndicator: false
        )
        XCTAssertNotEqual(state1, state4)

        // Different dirty
        let state5 = StatusIndicatorsViewState(
            needsHungryIndicator: false,
            needsSleepyIndicator: false,
            needsDirtyIndicator: true,
            needsSickIndicator: false
        )
        XCTAssertNotEqual(state1, state5)

        // Different sick
        let state6 = StatusIndicatorsViewState(
            needsHungryIndicator: false,
            needsSleepyIndicator: false,
            needsDirtyIndicator: false,
            needsSickIndicator: true
        )
        XCTAssertNotEqual(state1, state6)
    }

    // MARK: - StatusIndicatorsView Tests

    func testStatusIndicatorsView_Equality() {
        let state = StatusIndicatorsViewState(
            needsHungryIndicator: false,
            needsSleepyIndicator: false,
            needsDirtyIndicator: false,
            needsSickIndicator: false
        )

        let view1 = StatusIndicatorsView(state: state)
        let view2 = StatusIndicatorsView(state: state)

        XCTAssertTrue(view1 == view2)

        let diffState = StatusIndicatorsViewState(
            needsHungryIndicator: true,
            needsSleepyIndicator: false,
            needsDirtyIndicator: false,
            needsSickIndicator: false
        )
        let view3 = StatusIndicatorsView(state: diffState)
        XCTAssertFalse(view1 == view3)
    }

    // MARK: - StatsBarViewState Tests

    func testStatsBarViewState_Equality() {
        let state1 = StatsBarViewState(
            lives: 3,
            energy: 80,
            training: 50,
            health: 90
        )

        // Identical
        let state2 = StatsBarViewState(
            lives: 3,
            energy: 80,
            training: 50,
            health: 90
        )
        XCTAssertEqual(state1, state2)

        // Different lives
        let state3 = StatsBarViewState(
            lives: 2,
            energy: 80,
            training: 50,
            health: 90
        )
        XCTAssertNotEqual(state1, state3)

        // Different energy
        let state4 = StatsBarViewState(
            lives: 3,
            energy: 79,
            training: 50,
            health: 90
        )
        XCTAssertNotEqual(state1, state4)

        // Different training
        let state5 = StatsBarViewState(
            lives: 3,
            energy: 80,
            training: 51,
            health: 90
        )
        XCTAssertNotEqual(state1, state5)

        // Different health
        let state6 = StatsBarViewState(
            lives: 3,
            energy: 80,
            training: 50,
            health: 0
        )
        XCTAssertNotEqual(state1, state6)
    }
}
