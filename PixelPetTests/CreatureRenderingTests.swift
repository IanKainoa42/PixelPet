import XCTest
import SwiftUI
@testable import PixelPet

final class CreatureRenderingTests: XCTestCase {

    // MARK: - ChatBubbleView Tests

    func testChatBubbleView_Equality() {
        let view1 = ChatBubbleView(text: "Hello", stage: .baby)
        let view2 = ChatBubbleView(text: "Hello", stage: .baby)

        // Same props -> Equal
        XCTAssertTrue(view1 == view2)

        let view3 = ChatBubbleView(text: "Hi", stage: .baby)
        // Different text -> Not Equal
        XCTAssertFalse(view1 == view3)

        let view4 = ChatBubbleView(text: "Hello", stage: .child)
        // Different stage -> Not Equal
        XCTAssertFalse(view1 == view4)
    }

    // MARK: - BouncingCreatureSprite Tests

    func testBouncingCreatureSprite_Equality() {
        let view1 = BouncingCreatureSprite(
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        // Same props, different closure
        let view2 = BouncingCreatureSprite(
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { print("Different closure") }
        )

        // Should be equal (closure ignored)
        XCTAssertTrue(view1 == view2)

        // Different stage
        let view3 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )
        XCTAssertFalse(view1 == view3)

        // Different mood
        let view4 = BouncingCreatureSprite(
            stage: .baby,
            mood: .sad,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )
        XCTAssertFalse(view1 == view4)

        // Different isSleeping
        let view5 = BouncingCreatureSprite(
            stage: .baby,
            mood: .happy,
            isSleeping: true,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )
        XCTAssertFalse(view1 == view5)

        // Different isDead
        let view6 = BouncingCreatureSprite(
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: true,
            isSick: false,
            onChatRequest: { }
        )
        XCTAssertFalse(view1 == view6)

        // Different isSick
        let view7 = BouncingCreatureSprite(
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: true,
            onChatRequest: { }
        )
        XCTAssertFalse(view1 == view7)
    }

    // MARK: - CreatureView Tests

    @MainActor
    func testCreatureView_Equality() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel()

        let state = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        let view1 = CreatureView(viewModel: viewModel1, state: state)
        let view2 = CreatureView(viewModel: viewModel1, state: state)

        // Same ViewModel, same state -> Equal
        XCTAssertTrue(view1 == view2)

        // Different ViewModel -> Not Equal (reference check)
        let view3 = CreatureView(viewModel: viewModel2, state: state)
        XCTAssertFalse(view1 == view3)

        // Different State -> Not Equal
        let diffState = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let view4 = CreatureView(viewModel: viewModel1, state: diffState)
        XCTAssertFalse(view1 == view4)
    }
}
