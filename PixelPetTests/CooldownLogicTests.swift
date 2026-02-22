import XCTest
@testable import PixelPet

final class CooldownLogicTests: XCTestCase {

    func testProgress_JustStarted() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(duration)

        // Progress should be 1.0 (full duration remaining)
        let progress = CooldownLogic.progress(end: end, duration: duration, now: now)
        XCTAssertEqual(progress, 1.0, accuracy: 0.001)
    }

    func testProgress_Halfway() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(5) // 5 seconds remaining

        // Progress should be 0.5
        let progress = CooldownLogic.progress(end: end, duration: duration, now: now)
        XCTAssertEqual(progress, 0.5, accuracy: 0.001)
    }

    func testProgress_Finished() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(-1) // 1 second ago

        // Progress should be 0.0
        let progress = CooldownLogic.progress(end: end, duration: duration, now: now)
        XCTAssertEqual(progress, 0.0, accuracy: 0.001)
    }

    func testProgress_ZeroDuration() {
        let now = Date()
        let duration: TimeInterval = 0
        let end = now.addingTimeInterval(10) // Technically end is in future but duration is 0

        // Should handle division by zero or treat as ready
        // Logic: if duration <= 0 { return 0 }
        let progress = CooldownLogic.progress(end: end, duration: duration, now: now)
        XCTAssertEqual(progress, 0.0, accuracy: 0.001)
    }

    func testIsActive_Active() {
        let now = Date()
        let end = now.addingTimeInterval(1)
        XCTAssertTrue(CooldownLogic.isActive(end: end, now: now))
    }

    func testIsActive_Inactive() {
        let now = Date()
        let end = now.addingTimeInterval(-1)
        XCTAssertFalse(CooldownLogic.isActive(end: end, now: now))
    }

    func testIsActive_Exact() {
        let now = Date()
        // Boundary condition
        XCTAssertFalse(CooldownLogic.isActive(end: now, now: now))
    }
}
