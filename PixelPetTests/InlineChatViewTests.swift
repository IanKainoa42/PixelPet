import XCTest
import SwiftUI
@testable import PixelPet

final class InlineChatViewTests: XCTestCase {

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
}
