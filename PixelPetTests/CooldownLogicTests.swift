import XCTest
@testable import PixelPet

final class CooldownLogicTests: XCTestCase {

    // MARK: - isActive Tests

    func testIsActive_WhenBeforeEnd_ReturnsTrue() {
        let now = Date()
        let end = now.addingTimeInterval(10)
        XCTAssertTrue(CooldownLogic.isActive(now: now, end: end))
    }

    func testIsActive_WhenAfterEnd_ReturnsFalse() {
        let now = Date()
        let end = now.addingTimeInterval(-10)
        XCTAssertFalse(CooldownLogic.isActive(now: now, end: end))
    }

    func testIsActive_WhenAtEnd_ReturnsFalse() {
        let now = Date()
        let end = now
        XCTAssertFalse(CooldownLogic.isActive(now: now, end: end))
    }

    // MARK: - progress Tests

    func testProgress_AtStart_ReturnsOne() {
        let now = Date()
        let end = now.addingTimeInterval(10)
        let duration: TimeInterval = 10

        let progress = CooldownLogic.progress(now: now, end: end, duration: duration)
        XCTAssertEqual(progress, 1.0, accuracy: 0.001)
    }

    func testProgress_AtMiddle_ReturnsPointFive() {
        let now = Date()
        let end = now.addingTimeInterval(5)
        let duration: TimeInterval = 10

        let progress = CooldownLogic.progress(now: now, end: end, duration: duration)
        XCTAssertEqual(progress, 0.5, accuracy: 0.001)
    }

    func testProgress_AtEnd_ReturnsZero() {
        let now = Date()
        let end = now
        let duration: TimeInterval = 10

        let progress = CooldownLogic.progress(now: now, end: end, duration: duration)
        XCTAssertEqual(progress, 0.0, accuracy: 0.001)
    }

    func testProgress_AfterEnd_ReturnsZero() {
        let now = Date()
        let end = now.addingTimeInterval(-5)
        let duration: TimeInterval = 10

        let progress = CooldownLogic.progress(now: now, end: end, duration: duration)
        XCTAssertEqual(progress, 0.0, accuracy: 0.001)
    }

    func testProgress_ZeroDuration_ReturnsZero() {
        let now = Date()
        let end = now.addingTimeInterval(10)
        let duration: TimeInterval = 0

        let progress = CooldownLogic.progress(now: now, end: end, duration: duration)
        XCTAssertEqual(progress, 0.0, accuracy: 0.001)
    }

    func testProgress_NegativeDuration_ReturnsZero() {
        let now = Date()
        let end = now.addingTimeInterval(10)
        let duration: TimeInterval = -10

        let progress = CooldownLogic.progress(now: now, end: end, duration: duration)
        XCTAssertEqual(progress, 0.0, accuracy: 0.001)
    }

    func testProgress_ShortRemaining_ReturnsSmallProgress() {
        let now = Date()
        let end = now.addingTimeInterval(1)
        let duration: TimeInterval = 10

        let progress = CooldownLogic.progress(now: now, end: end, duration: duration)
        XCTAssertEqual(progress, 0.1, accuracy: 0.001)
    }
}
