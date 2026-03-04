import XCTest
import SwiftUI
@testable import PixelPet

final class CooldownOverlayViewTests: XCTestCase {

    func testCooldownOverlayView_Initialization() {
        let end = Date().addingTimeInterval(10)
        let view = CooldownOverlayView(cooldownEnd: end, duration: 10)

        XCTAssertEqual(view.duration, 10)
        XCTAssertEqual(view.cooldownEnd, end)
    }

    func testCooldownOverlayRectView_Initialization() {
        let end = Date().addingTimeInterval(5)
        let view = CooldownOverlayRectView(cooldownEnd: end, duration: 5, cornerRadius: 8)

        XCTAssertEqual(view.duration, 5)
        XCTAssertEqual(view.cooldownEnd, end)
        XCTAssertEqual(view.cornerRadius, 8)
    }
}
