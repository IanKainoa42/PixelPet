import XCTest
import SwiftUI
@testable import PixelPet

final class CreatureViewTests: XCTestCase {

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

        let state2 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        XCTAssertEqual(state1, state2, "States with identical properties should be equal")
    }

    func testCreatureViewState_Inequality() {
        let baseState = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        // Change speech
        XCTAssertNotEqual(baseState, CreatureViewState(
            speech: "Hi", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false
        ))
        XCTAssertNotEqual(baseState, CreatureViewState(
            speech: nil, stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false
        ))

        // Change stage
        XCTAssertNotEqual(baseState, CreatureViewState(
            speech: "Hello", stage: .child, mood: .happy, isSleeping: false, isDead: false, isSick: false
        ))

        // Change mood
        XCTAssertNotEqual(baseState, CreatureViewState(
            speech: "Hello", stage: .baby, mood: .sad, isSleeping: false, isDead: false, isSick: false
        ))

        // Change isSleeping
        XCTAssertNotEqual(baseState, CreatureViewState(
            speech: "Hello", stage: .baby, mood: .happy, isSleeping: true, isDead: false, isSick: false
        ))

        // Change isDead
        XCTAssertNotEqual(baseState, CreatureViewState(
            speech: "Hello", stage: .baby, mood: .happy, isSleeping: false, isDead: true, isSick: false
        ))

        // Change isSick
        XCTAssertNotEqual(baseState, CreatureViewState(
            speech: "Hello", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: true
        ))
    }

    // MARK: - CreatureView Equatable Tests

    func testCreatureView_Equality() {
        let viewModel1 = GameViewModel()
        let state1 = CreatureViewState(
            speech: "Test", stage: .teen, mood: .neutral, isSleeping: false, isDead: false, isSick: false
        )

        let view1 = CreatureView(viewModel: viewModel1, state: state1)
        let view2 = CreatureView(viewModel: viewModel1, state: state1)

        XCTAssertTrue(view1 == view2, "Views with same ViewModel reference and same state should be equal")
    }

    func testCreatureView_Inequality_DifferentViewModel() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel() // Different reference

        let state = CreatureViewState(
            speech: "Test", stage: .teen, mood: .neutral, isSleeping: false, isDead: false, isSick: false
        )

        let view1 = CreatureView(viewModel: viewModel1, state: state)
        let view2 = CreatureView(viewModel: viewModel2, state: state)

        XCTAssertFalse(view1 == view2, "Views with different ViewModel references should not be equal")
    }

    func testCreatureView_Inequality_DifferentState() {
        let viewModel = GameViewModel()

        let state1 = CreatureViewState(
            speech: "Test", stage: .teen, mood: .neutral, isSleeping: false, isDead: false, isSick: false
        )
        let state2 = CreatureViewState(
            speech: "Different", stage: .teen, mood: .neutral, isSleeping: false, isDead: false, isSick: false
        )

        let view1 = CreatureView(viewModel: viewModel, state: state1)
        let view2 = CreatureView(viewModel: viewModel, state: state2)

        XCTAssertFalse(view1 == view2, "Views with same ViewModel but different states should not be equal")
    }
}
