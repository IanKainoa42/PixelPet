import XCTest
import SwiftUI
@testable import PixelPet

final class ChatBubbleViewTests: XCTestCase {

    func testFontForStage_Egg() {
        let view = ChatBubbleView(text: "Test", stage: .egg)
        XCTAssertEqual(String(describing: view.fontForStage), String(describing: Font.system(size: 14)))
    }

    func testFontForStage_Baby() {
        let view = ChatBubbleView(text: "Test", stage: .baby)
        XCTAssertEqual(String(describing: view.fontForStage), String(describing: Font.system(size: 18, weight: .bold, design: .rounded)))
    }

    func testFontForStage_Child() {
        let view = ChatBubbleView(text: "Test", stage: .child)
        XCTAssertEqual(String(describing: view.fontForStage), String(describing: Font.system(size: 14, weight: .medium, design: .rounded)))
    }

    func testFontForStage_Teen() {
        let view = ChatBubbleView(text: "Test", stage: .teen)
        XCTAssertEqual(String(describing: view.fontForStage), String(describing: Font.system(size: 12, design: .rounded)))
    }

    func testFontForStage_Adults() {
        // All adults share the default case
        let expected = String(describing: Font.system(size: 12))

        let adultView = ChatBubbleView(text: "Test", stage: .adult)
        XCTAssertEqual(String(describing: adultView.fontForStage), expected)

        let happyView = ChatBubbleView(text: "Test", stage: .adultHappy)
        XCTAssertEqual(String(describing: happyView.fontForStage), expected)

        let strongView = ChatBubbleView(text: "Test", stage: .adultStrong)
        XCTAssertEqual(String(describing: strongView.fontForStage), expected)

        let neglectedView = ChatBubbleView(text: "Test", stage: .adultNeglected)
        XCTAssertEqual(String(describing: neglectedView.fontForStage), expected)
    }
}
