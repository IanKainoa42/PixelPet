import XCTest
import SwiftUI
@testable import PixelPet

final class LCDViewTests: XCTestCase {

    // MARK: - ActionFeedback Equality Tests

    func testActionFeedback_Equality() {
        let feedback1 = LCDViewState.ActionFeedback(iconType: .feed, text: "Yum")
        let feedback2 = LCDViewState.ActionFeedback(iconType: .feed, text: "Yum")

        // Identical
        XCTAssertEqual(feedback1, feedback2)

        // Different icon
        let feedback3 = LCDViewState.ActionFeedback(iconType: .clean, text: "Yum")
        XCTAssertNotEqual(feedback1, feedback3)

        // Different text
        let feedback4 = LCDViewState.ActionFeedback(iconType: .feed, text: "Tasty")
        XCTAssertNotEqual(feedback1, feedback4)

        // One nil icon
        let feedback5 = LCDViewState.ActionFeedback(iconType: nil, text: "Yum")
        XCTAssertNotEqual(feedback1, feedback5)
    }

    // MARK: - LCDViewState Equality Tests

    func testLCDViewState_Equality() {
        let feedback = LCDViewState.ActionFeedback(iconType: .feed, text: "Yum")

        let state1 = LCDViewState(
            stats: StatsBarViewState(
                lives: 3,
                energy: 80,
                training: 50,
                health: 90
            ),
            indicators: StatusIndicatorsViewState(
                needsHungryIndicator: false,
                needsSleepyIndicator: false,
                needsDirtyIndicator: false,
                needsSickIndicator: false
            ),
            creature: CreatureViewState(
                speech: "Hello",
                stage: .baby,
                mood: .happy,
                isSleeping: false,
                isDead: false,
                isSick: false
            ),
            hunger: 70,
            hygiene: 60,
            actionFeedback: feedback,
            showingChat: false
        )

        // Identical
        let state2 = LCDViewState(
            stats: StatsBarViewState(
                lives: 3,
                energy: 80,
                training: 50,
                health: 90
            ),
            indicators: StatusIndicatorsViewState(
                needsHungryIndicator: false,
                needsSleepyIndicator: false,
                needsDirtyIndicator: false,
                needsSickIndicator: false
            ),
            creature: CreatureViewState(
                speech: "Hello",
                stage: .baby,
                mood: .happy,
                isSleeping: false,
                isDead: false,
                isSick: false
            ),
            hunger: 70,
            hygiene: 60,
            actionFeedback: feedback,
            showingChat: false
        )
        XCTAssertEqual(state1, state2)

        // Difference in Stats
        XCTAssertNotEqual(state1, copy(state1, lives: 2))
        XCTAssertNotEqual(state1, copy(state1, energy: 81))

        // Difference in Progress Bars
        XCTAssertNotEqual(state1, copy(state1, hunger: 71))

        // Difference in Status Indicators
        XCTAssertNotEqual(state1, copy(state1, needsHungryIndicator: true))

        // Difference in Creature State
        XCTAssertNotEqual(state1, copy(state1, stage: .child))
        XCTAssertNotEqual(state1, copy(state1, mood: .sad))
        XCTAssertNotEqual(state1, copy(state1, speech: "Hi"))
        XCTAssertNotEqual(state1, copy(state1, isSleeping: true))

        // Difference in Chat/Feedback
        let otherFeedback = LCDViewState.ActionFeedback(iconType: .sleep, text: "Zzz")
        XCTAssertNotEqual(state1, copy(state1, actionFeedback: otherFeedback))
        XCTAssertNotEqual(state1, copy(state1, showingChat: true))
    }

    // Helper to copy and modify state for cleaner tests
    private func copy(_ state: LCDViewState,
                      lives: Int? = nil,
                      energy: Int? = nil,
                      hunger: Int? = nil,
                      needsHungryIndicator: Bool? = nil,
                      stage: EvolutionStage? = nil,
                      mood: Mood? = nil,
                      speech: String? = nil,
                      isSleeping: Bool? = nil,
                      actionFeedback: LCDViewState.ActionFeedback?? = nil, // Double optional to allow passing nil
                      showingChat: Bool? = nil) -> LCDViewState {

        LCDViewState(
            stats: StatsBarViewState(
                lives: lives ?? state.stats.lives,
                energy: energy ?? state.stats.energy,
                training: state.stats.training,
                health: state.stats.health
            ),
            indicators: StatusIndicatorsViewState(
                needsHungryIndicator: needsHungryIndicator ?? state.indicators.needsHungryIndicator,
                needsSleepyIndicator: state.indicators.needsSleepyIndicator,
                needsDirtyIndicator: state.indicators.needsDirtyIndicator,
                needsSickIndicator: state.indicators.needsSickIndicator
            ),
            creature: CreatureViewState(
                speech: speech ?? state.creature.speech,
                stage: stage ?? state.creature.stage,
                mood: mood ?? state.creature.mood,
                isSleeping: isSleeping ?? state.creature.isSleeping,
                isDead: state.creature.isDead,
                isSick: state.creature.isSick
            ),
            hunger: hunger ?? state.hunger,
            hygiene: state.hygiene,
            actionFeedback: actionFeedback ?? state.actionFeedback,
            showingChat: showingChat ?? state.showingChat
        )
    }

    // MARK: - LCDView Equality Tests

    func testLCDView_Equality() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel()

        let state = LCDViewState(
            stats: StatsBarViewState(
                lives: 3,
                energy: 80,
                training: 50,
                health: 90
            ),
            indicators: StatusIndicatorsViewState(
                needsHungryIndicator: false,
                needsSleepyIndicator: false,
                needsDirtyIndicator: false,
                needsSickIndicator: false
            ),
            creature: CreatureViewState(
                speech: nil,
                stage: .baby,
                mood: .happy,
                isSleeping: false,
                isDead: false,
                isSick: false
            ),
            hunger: 70,
            hygiene: 60,
            actionFeedback: nil,
            showingChat: false
        )

        let view1 = LCDView(state: state, viewModel: viewModel1)
        let view2 = LCDView(state: state, viewModel: viewModel1)

        // Same state, same VM -> Equal
        XCTAssertTrue(view1 == view2)

        // Different VM -> Not Equal (because of === check)
        let view3 = LCDView(state: state, viewModel: viewModel2)
        XCTAssertFalse(view1 == view3)

        // Different state -> Not Equal
        let stateDiff = copy(state, lives: 2)
        let view4 = LCDView(state: stateDiff, viewModel: viewModel1)
        XCTAssertFalse(view1 == view4)
    }
}
