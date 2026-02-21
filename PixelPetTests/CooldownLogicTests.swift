import XCTest
@testable import PixelPet

final class CooldownLogicTests: XCTestCase {

    // MARK: - isActive Tests

    func testIsActive_BeforeEnd() {
        let now = Date()
        let end = now.addingTimeInterval(5)
        XCTAssertTrue(CooldownLogic.isActive(end: end, now: now))
    }

    func testIsActive_AfterEnd() {
        let now = Date()
        let end = now.addingTimeInterval(-5)
        XCTAssertFalse(CooldownLogic.isActive(end: end, now: now))
    }

    func testIsActive_ExactlyAtEnd() {
        let now = Date()
        let end = now
        XCTAssertFalse(CooldownLogic.isActive(end: end, now: now))
    }

    // MARK: - progress Tests

    func testProgress_Start() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(duration)

        // At start, remaining = duration. progress = 1.0
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: now), 1.0, accuracy: 0.001)
    }

    func testProgress_Middle() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(5) // 5 seconds remaining

        // 5 / 10 = 0.5
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: now), 0.5, accuracy: 0.001)
    }

    func testProgress_End() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now

        // Remaining = 0. progress = 0.0
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: now), 0.0, accuracy: 0.001)
    }

    func testProgress_AfterEnd() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(-5)

        // Remaining = -5. progress = 0.0 (clamped)
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: now), 0.0, accuracy: 0.001)
    }

    func testProgress_BeforeStart() {
        // Cooldown ends in 15s, but duration is 10s (started 5s in future?)
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(15)

        // Remaining = 15. progress = 1.0 (clamped)
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: now), 1.0, accuracy: 0.001)
    }
}
