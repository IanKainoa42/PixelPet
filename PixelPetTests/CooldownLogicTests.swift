import XCTest
@testable import PixelPet

final class CooldownLogicTests: XCTestCase {

    func testProgress_CalculatesCorrectly() {
        let now = Date()
        let duration: TimeInterval = 10
        let end = now.addingTimeInterval(duration)

        // Start of cooldown
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: now), 1.0, accuracy: 0.01)

        // Halfway
        let halfway = now.addingTimeInterval(5)
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: halfway), 0.5, accuracy: 0.01)

        // Near end
        let nearEnd = now.addingTimeInterval(9)
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: nearEnd), 0.1, accuracy: 0.01)

        // Finished
        let finished = now.addingTimeInterval(11)
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: duration, now: finished), 0.0, accuracy: 0.01)
    }

    func testProgress_HandlesZeroDuration() {
        let now = Date()
        let end = now
        XCTAssertEqual(CooldownLogic.progress(end: end, duration: 0, now: now), 0.0)
    }

    func testIsActive_ReturnsCorrectStatus() {
        let now = Date()
        let end = now.addingTimeInterval(10)

        // Before end
        XCTAssertTrue(CooldownLogic.isActive(end: end, now: now))

        // At end (considering strictly less than)
        XCTAssertFalse(CooldownLogic.isActive(end: end, now: end))

        // After end
        XCTAssertFalse(CooldownLogic.isActive(end: end, now: now.addingTimeInterval(11)))
    }
}
