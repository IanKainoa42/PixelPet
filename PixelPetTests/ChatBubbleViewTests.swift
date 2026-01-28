import XCTest
import SwiftUI
@testable import PixelPet

final class ChatBubbleViewTests: XCTestCase {

    func testFontForStage_Egg() {
        let view = ChatBubbleView(text: "Test", stage: .egg)
        let font = view.fontForStage

        // Asserting strictly on Font equality can be tricky if environments differ,
        // but for unit tests it should work if constructed identically.
        XCTAssertEqual(font, .system(size: 14))
    }

    func testFontForStage_Baby() {
        let view = ChatBubbleView(text: "Test", stage: .baby)
        let font = view.fontForStage

        XCTAssertEqual(font, .system(size: 18, weight: .bold, design: .rounded))
    }

    func testFontForStage_Child() {
        let view = ChatBubbleView(text: "Test", stage: .child)
        let font = view.fontForStage

        XCTAssertEqual(font, .system(size: 14, weight: .medium, design: .rounded))
    }

    func testFontForStage_Teen() {
        let view = ChatBubbleView(text: "Test", stage: .teen)
        let font = view.fontForStage

        XCTAssertEqual(font, .system(size: 12, design: .rounded))
    }

    func testFontForStage_Adult() {
        let view = ChatBubbleView(text: "Test", stage: .adult)
        let font = view.fontForStage

        XCTAssertEqual(font, .system(size: 12))
    }

    func testFontForStage_AdultHappy() {
        let view = ChatBubbleView(text: "Test", stage: .adultHappy)
        let font = view.fontForStage

        // Should fall through to default
        XCTAssertEqual(font, .system(size: 12))
    }
}
