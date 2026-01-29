import XCTest
import SwiftUI
@testable import PixelPet

final class ChatBubbleViewTests: XCTestCase {

    func testFontForStage_Egg() {
        let view = ChatBubbleView(text: "Test", stage: .egg)
        XCTAssertEqual(view.fontForStage, .system(size: 14))
    }

    func testFontForStage_Baby() {
        let view = ChatBubbleView(text: "Test", stage: .baby)
        XCTAssertEqual(view.fontForStage, .system(size: 18, weight: .bold, design: .rounded))
    }

    func testFontForStage_Child() {
        let view = ChatBubbleView(text: "Test", stage: .child)
        XCTAssertEqual(view.fontForStage, .system(size: 14, weight: .medium, design: .rounded))
    }

    func testFontForStage_Teen() {
        let view = ChatBubbleView(text: "Test", stage: .teen)
        XCTAssertEqual(view.fontForStage, .system(size: 12, design: .rounded))
    }

    func testFontForStage_Adults() {
        // All adults share the default case
        let adultView = ChatBubbleView(text: "Test", stage: .adult)
        XCTAssertEqual(adultView.fontForStage, .system(size: 12))

        let happyView = ChatBubbleView(text: "Test", stage: .adultHappy)
        XCTAssertEqual(happyView.fontForStage, .system(size: 12))

        let strongView = ChatBubbleView(text: "Test", stage: .adultStrong)
        XCTAssertEqual(strongView.fontForStage, .system(size: 12))

        let neglectedView = ChatBubbleView(text: "Test", stage: .adultNeglected)
        XCTAssertEqual(neglectedView.fontForStage, .system(size: 12))
    }
}
