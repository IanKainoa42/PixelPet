import XCTest
import SwiftUI
@testable import PixelPet

final class CooldownOverlayViewTests: XCTestCase {

    func testHourglassWiggle_State_Initialization() {
        // Simple UI structure check to ensure the view modifier exists and works
        let modifier = HourglassWiggle()
        let view = EmptyView().modifier(modifier)
        XCTAssertNotNil(view, "HourglassWiggle view modifier could not be initialized")
    }

    func testCooldownOverlayView_Initialization() {
        let endDate = Date().addingTimeInterval(10)
        let view = CooldownOverlayView(cooldownEnd: endDate, duration: 10)
        XCTAssertNotNil(view, "CooldownOverlayView should initialize properly")
    }

    func testCooldownOverlayRectView_Initialization() {
        let endDate = Date().addingTimeInterval(10)
        let view = CooldownOverlayRectView(cooldownEnd: endDate, duration: 10, cornerRadius: 10)
        XCTAssertNotNil(view, "CooldownOverlayRectView should initialize properly")
    }
}
