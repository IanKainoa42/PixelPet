import XCTest
@testable import PixelPet

final class InlineChatViewTests: XCTestCase {
    func testInlineChatViewStateEquatable() {
        let state1 = InlineChatViewState(stage: .baby)
        let state2 = InlineChatViewState(stage: .baby)
        let state3 = InlineChatViewState(stage: .child)

        XCTAssertEqual(state1, state2, "States with the same stage should be equal")
        XCTAssertNotEqual(state1, state3, "States with different stages should not be equal")
    }

    func testInlineChatViewEquatable() {
        let state1 = InlineChatViewState(stage: .baby)
        let state2 = InlineChatViewState(stage: .child)

        let view1 = InlineChatView(state: state1, onSend: { _ in }, onClose: {})
        let view2 = InlineChatView(state: state1, onSend: { _ in }, onClose: {})
        let view3 = InlineChatView(state: state2, onSend: { _ in }, onClose: {})

        XCTAssertEqual(view1, view2, "Views with same state should be equal")
        XCTAssertNotEqual(view1, view3, "Views with different state should not be equal")
    }
}
