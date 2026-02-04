import XCTest
@testable import PixelPet

final class LCDViewTests: XCTestCase {

    // MARK: - LCDViewState Tests

    func testLCDViewState_Equality() {
        // Base state
        let state1 = LCDViewState(
            lives: 3,
            energy: 100,
            training: 50,
            health: 100,
            hunger: 80,
            hygiene: 90,
            needsHungryIndicator: false,
            needsSleepyIndicator: false,
            needsDirtyIndicator: false,
            needsSickIndicator: false,
            stage: .baby,
            mood: .happy,
            speech: "Peep!",
            isSleeping: false,
            isDead: false,
            isSick: false,
            actionFeedback: nil,
            showingChat: false
        )

        // Identical state
        let state2 = LCDViewState(
            lives: 3,
            energy: 100,
            training: 50,
            health: 100,
            hunger: 80,
            hygiene: 90,
            needsHungryIndicator: false,
            needsSleepyIndicator: false,
            needsDirtyIndicator: false,
            needsSickIndicator: false,
            stage: .baby,
            mood: .happy,
            speech: "Peep!",
            isSleeping: false,
            isDead: false,
            isSick: false,
            actionFeedback: nil,
            showingChat: false
        )

        XCTAssertEqual(state1, state2)

        // Varied states (one change per check)

        // Lives
        XCTAssertNotEqual(state1, LCDViewState(
            lives: 2,
            energy: 100, training: 50, health: 100, hunger: 80, hygiene: 90,
            needsHungryIndicator: false, needsSleepyIndicator: false, needsDirtyIndicator: false, needsSickIndicator: false,
            stage: .baby, mood: .happy, speech: "Peep!", isSleeping: false, isDead: false, isSick: false,
            actionFeedback: nil, showingChat: false
        ))

        // Energy
        XCTAssertNotEqual(state1, LCDViewState(
            lives: 3,
            energy: 99, training: 50, health: 100, hunger: 80, hygiene: 90,
            needsHungryIndicator: false, needsSleepyIndicator: false, needsDirtyIndicator: false, needsSickIndicator: false,
            stage: .baby, mood: .happy, speech: "Peep!", isSleeping: false, isDead: false, isSick: false,
            actionFeedback: nil, showingChat: false
        ))

        // Stage
        XCTAssertNotEqual(state1, LCDViewState(
            lives: 3,
            energy: 100, training: 50, health: 100, hunger: 80, hygiene: 90,
            needsHungryIndicator: false, needsSleepyIndicator: false, needsDirtyIndicator: false, needsSickIndicator: false,
            stage: .egg, mood: .happy, speech: "Peep!", isSleeping: false, isDead: false, isSick: false,
            actionFeedback: nil, showingChat: false
        ))

        // Mood
        XCTAssertNotEqual(state1, LCDViewState(
            lives: 3,
            energy: 100, training: 50, health: 100, hunger: 80, hygiene: 90,
            needsHungryIndicator: false, needsSleepyIndicator: false, needsDirtyIndicator: false, needsSickIndicator: false,
            stage: .baby, mood: .sad, speech: "Peep!", isSleeping: false, isDead: false, isSick: false,
            actionFeedback: nil, showingChat: false
        ))

        // Speech
        XCTAssertNotEqual(state1, LCDViewState(
            lives: 3,
            energy: 100, training: 50, health: 100, hunger: 80, hygiene: 90,
            needsHungryIndicator: false, needsSleepyIndicator: false, needsDirtyIndicator: false, needsSickIndicator: false,
            stage: .baby, mood: .happy, speech: "Mama!", isSleeping: false, isDead: false, isSick: false,
            actionFeedback: nil, showingChat: false
        ))

        // IsSleeping
        XCTAssertNotEqual(state1, LCDViewState(
            lives: 3,
            energy: 100, training: 50, health: 100, hunger: 80, hygiene: 90,
            needsHungryIndicator: false, needsSleepyIndicator: false, needsDirtyIndicator: false, needsSickIndicator: false,
            stage: .baby, mood: .happy, speech: "Peep!", isSleeping: true, isDead: false, isSick: false,
            actionFeedback: nil, showingChat: false
        ))

        // ActionFeedback
        XCTAssertNotEqual(state1, LCDViewState(
            lives: 3,
            energy: 100, training: 50, health: 100, hunger: 80, hygiene: 90,
            needsHungryIndicator: false, needsSleepyIndicator: false, needsDirtyIndicator: false, needsSickIndicator: false,
            stage: .baby, mood: .happy, speech: "Peep!", isSleeping: false, isDead: false, isSick: false,
            actionFeedback: LCDViewState.ActionFeedback(iconType: .feed, text: "Yum!"), showingChat: false
        ))
    }

    // MARK: - ActionFeedback Tests

    func testActionFeedback_Equality() {
        let feedback1 = LCDViewState.ActionFeedback(iconType: .feed, text: "Yum!")
        let feedback2 = LCDViewState.ActionFeedback(iconType: .feed, text: "Yum!")

        XCTAssertEqual(feedback1, feedback2)

        // Different icon
        XCTAssertNotEqual(feedback1, LCDViewState.ActionFeedback(iconType: .play, text: "Yum!"))

        // Different text
        XCTAssertNotEqual(feedback1, LCDViewState.ActionFeedback(iconType: .feed, text: "Fun!"))

        // Nil icon
        XCTAssertNotEqual(feedback1, LCDViewState.ActionFeedback(iconType: nil, text: "Yum!"))
    }
}
