import XCTest
import SwiftUI
@testable import PixelPet

final class ChatBubbleViewTests: XCTestCase {

    func testFontForStage() {
        // Egg
        let eggView = ChatBubbleView(text: "test", stage: .egg)
        XCTAssertEqual(String(describing: eggView.fontForStage), String(describing: Font.system(size: 14)))

        // Baby
        let babyView = ChatBubbleView(text: "test", stage: .baby)
        XCTAssertEqual(String(describing: babyView.fontForStage), String(describing: Font.system(size: 18, weight: .bold, design: .rounded)))

        // Child
        let childView = ChatBubbleView(text: "test", stage: .child)
        XCTAssertEqual(String(describing: childView.fontForStage), String(describing: Font.system(size: 14, weight: .medium, design: .rounded)))

        // Teen
        let teenView = ChatBubbleView(text: "test", stage: .teen)
        XCTAssertEqual(String(describing: teenView.fontForStage), String(describing: Font.system(size: 12, design: .rounded)))

        // Adult (default)
        let adultView = ChatBubbleView(text: "test", stage: .adult)
        XCTAssertEqual(String(describing: adultView.fontForStage), String(describing: Font.system(size: 12)))

        let adultHappyView = ChatBubbleView(text: "test", stage: .adultHappy)
        XCTAssertEqual(String(describing: adultHappyView.fontForStage), String(describing: Font.system(size: 12)))
    }
}
