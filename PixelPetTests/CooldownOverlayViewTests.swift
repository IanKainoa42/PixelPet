import XCTest
import SwiftUI
@testable import PixelPet

final class CooldownOverlayViewTests: XCTestCase {

    // While we cannot test TimelineView internal rendering ticks natively in XCTest,
    // we can verify the view can be initialized correctly and that the integrated
    // CooldownLogic calculates correctly for the view's properties.

    func testCooldownOverlayView_Initialization_And_LogicIntegration() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(duration)

        let view = CooldownOverlayView(cooldownEnd: end, duration: duration)

        XCTAssertEqual(view.cooldownEnd, end)
        XCTAssertEqual(view.duration, duration)

        // Verify CooldownLogic correctly assesses the active state which controls the view's primary branch
        let isActive = CooldownLogic.isActive(now: now, end: view.cooldownEnd)
        XCTAssertTrue(isActive, "Cooldown should be active upon initialization before expiration")

        let progress = CooldownLogic.progress(now: now, end: view.cooldownEnd, duration: view.duration)
        XCTAssertEqual(progress, 1.0, accuracy: 0.001, "Progress should be 1.0 (full) initially")

        // Fast forward 5 seconds
        let midPoint = now.addingTimeInterval(5)
        let midProgress = CooldownLogic.progress(now: midPoint, end: view.cooldownEnd, duration: view.duration)
        XCTAssertEqual(midProgress, 0.5, accuracy: 0.001, "Progress should be 0.5 at halfway mark")

        // After expiration
        let after = now.addingTimeInterval(11)
        let isInactive = CooldownLogic.isActive(now: after, end: view.cooldownEnd)
        XCTAssertFalse(isInactive, "Cooldown should be inactive after expiration")
    }

    func testCooldownOverlayRectView_Initialization_And_LogicIntegration() {
        let now = Date()
        let duration: TimeInterval = 5
        let end = now.addingTimeInterval(duration)
        let cornerRadius: CGFloat = 12

        let view = CooldownOverlayRectView(
            cooldownEnd: end,
            duration: duration,
            cornerRadius: cornerRadius
        )

        XCTAssertEqual(view.cooldownEnd, end)
        XCTAssertEqual(view.duration, duration)
        XCTAssertEqual(view.cornerRadius, cornerRadius)

        // Verify logic integration used by Canvas segments
        let segmentCount = 5
        let segmentThreshold = Double(3) / Double(segmentCount) // 0.6 threshold

        let testDate = end.addingTimeInterval(-2) // 3 seconds passed, 2 remaining
        let progress = CooldownLogic.progress(now: testDate, end: view.cooldownEnd, duration: view.duration)
        XCTAssertEqual(progress, 0.4, accuracy: 0.001)

        XCTAssertFalse(progress >= segmentThreshold, "Segment 3 should not be filled when progress is 0.4")
    }
}
