import XCTest
import SwiftUI
@testable import PixelPet

final class RenderingOptimizationTests: XCTestCase {

    // MARK: - StatsBarViewState Tests

    func testStatsBarViewState_Equality() {
        let state1 = StatsBarViewState(lives: 3, energy: 50, training: 20, health: 100)
        let state2 = StatsBarViewState(lives: 3, energy: 50, training: 20, health: 100)

        // Identical
        XCTAssertEqual(state1, state2)

        // Differences
        XCTAssertNotEqual(state1, StatsBarViewState(lives: 2, energy: 50, training: 20, health: 100))
        XCTAssertNotEqual(state1, StatsBarViewState(lives: 3, energy: 51, training: 20, health: 100))
        XCTAssertNotEqual(state1, StatsBarViewState(lives: 3, energy: 50, training: 0, health: 100))
        XCTAssertNotEqual(state1, StatsBarViewState(lives: 3, energy: 50, training: 20, health: 99))
    }

    // MARK: - ProgressBarView Tests

    func testProgressBarView_CustomEquality() {
        // Scenario: 10 segments, value 0-100. Each segment represents 10 units.
        // Logic: isFilled = value >= (index + 1) * 10

        let view1 = ProgressBarView(iconType: .hunger, value: 15, segments: 10)
        // 15 >= 10 (seg 0 filled). 15 < 20 (seg 1 empty). Total 1 segment.

        let view2 = ProgressBarView(iconType: .hunger, value: 19, segments: 10)
        // 19 >= 10 (seg 0 filled). 19 < 20 (seg 1 empty). Total 1 segment.

        // Visually identical - should be equal
        XCTAssertTrue(view1 == view2, "ProgressBarViews with same visible segments should be equal")

        let view3 = ProgressBarView(iconType: .hunger, value: 20, segments: 10)
        // 20 >= 20 (seg 1 filled). Total 2 segments.

        // Visually different - should not be equal
        XCTAssertFalse(view1 == view3, "ProgressBarViews with different visible segments should not be equal")

        // Different icon
        let view4 = ProgressBarView(iconType: .clean, value: 15, segments: 10)
        XCTAssertFalse(view1 == view4, "ProgressBarViews with different icons should not be equal")
    }

    // MARK: - QuickChatBubblesViewState Tests

    func testQuickChatBubblesViewState_Equality() {
        let state1 = QuickChatBubblesViewState(stage: .baby)
        let state2 = QuickChatBubblesViewState(stage: .baby)
        XCTAssertEqual(state1, state2)

        let state3 = QuickChatBubblesViewState(stage: .adult)
        XCTAssertNotEqual(state1, state3)
    }

    func testQuickChatBubblesView_Equality() {
        let state = QuickChatBubblesViewState(stage: .baby)
        // Closures are ignored in equality check
        let view1 = QuickChatBubblesView(state: state, onChat: { _ in })
        let view2 = QuickChatBubblesView(state: state, onChat: { _ in print("Different closure") })

        XCTAssertTrue(view1 == view2)

        let view3 = QuickChatBubblesView(state: QuickChatBubblesViewState(stage: .adult), onChat: { _ in })
        XCTAssertFalse(view1 == view3)
    }

    // MARK: - InlineChatViewState Tests

    func testInlineChatViewState_Equality() {
        let state1 = InlineChatViewState(stage: .baby)
        let state2 = InlineChatViewState(stage: .baby)
        XCTAssertEqual(state1, state2)

        let state3 = InlineChatViewState(stage: .adult)
        XCTAssertNotEqual(state1, state3)
    }

    func testInlineChatView_Equality() {
        let state = InlineChatViewState(stage: .baby)
        let view1 = InlineChatView(state: state, onSend: { _ in }, onClose: {})
        let view2 = InlineChatView(state: state, onSend: { _ in print("diff") }, onClose: { print("diff") })

        XCTAssertTrue(view1 == view2)

        let view3 = InlineChatView(state: InlineChatViewState(stage: .adult), onSend: { _ in }, onClose: {})
        XCTAssertFalse(view1 == view3)
    }

    // MARK: - ChatBubbleView Tests

    func testChatBubbleView_Equality() {
        let view1 = ChatBubbleView(text: "Hello", stage: .baby)
        let view2 = ChatBubbleView(text: "Hello", stage: .baby)

        // Identical
        XCTAssertTrue(view1 == view2, "ChatBubbleViews with same text and stage should be equal")

        // Differences
        let view3 = ChatBubbleView(text: "Hi", stage: .baby)
        XCTAssertFalse(view1 == view3, "ChatBubbleViews with different text should not be equal")

        let view4 = ChatBubbleView(text: "Hello", stage: .child)
        XCTAssertFalse(view1 == view4, "ChatBubbleViews with different stage should not be equal")
    }

    // MARK: - CooldownOverlayView Tests

    func testCooldownOverlayView_Equality() {
        let date1 = Date(timeIntervalSince1970: 1000)
        let date2 = Date(timeIntervalSince1970: 2000)

        let view1 = CooldownOverlayView(cooldownEnd: date1, duration: 10)
        let view2 = CooldownOverlayView(cooldownEnd: date1, duration: 10)

        // Identical
        XCTAssertEqual(view1, view2)

        // Differences
        let view3 = CooldownOverlayView(cooldownEnd: date2, duration: 10)
        XCTAssertNotEqual(view1, view3)

        let view4 = CooldownOverlayView(cooldownEnd: date1, duration: 20)
        XCTAssertNotEqual(view1, view4)
    }

    func testCooldownOverlayRectView_Equality() {
        let date1 = Date(timeIntervalSince1970: 1000)
        let date2 = Date(timeIntervalSince1970: 2000)

        let view1 = CooldownOverlayRectView(cooldownEnd: date1, duration: 10, cornerRadius: 8)
        let view2 = CooldownOverlayRectView(cooldownEnd: date1, duration: 10, cornerRadius: 8)

        // Identical
        XCTAssertEqual(view1, view2)

        // Differences
        let view3 = CooldownOverlayRectView(cooldownEnd: date2, duration: 10, cornerRadius: 8)
        XCTAssertNotEqual(view1, view3)

        let view4 = CooldownOverlayRectView(cooldownEnd: date1, duration: 20, cornerRadius: 8)
        XCTAssertNotEqual(view1, view4)

        let view5 = CooldownOverlayRectView(cooldownEnd: date1, duration: 10, cornerRadius: 12)
        XCTAssertNotEqual(view1, view5)
    }
}
