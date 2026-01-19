import XCTest
@testable import PixelPet

final class GameStateTests: XCTestCase {

    var state: GameState!

    override func setUp() {
        super.setUp()
        state = GameState()
    }

    override func tearDown() {
        state = nil
        super.tearDown()
    }

    // MARK: - Computed Properties Tests

    func testIsAlive() {
        // Alive by default (health 100, !isDead)
        state.health = 100
        state.isDead = false
        XCTAssertTrue(state.isAlive)

        // Dead flag
        state.isDead = true
        XCTAssertFalse(state.isAlive)

        // Zero health
        state.isDead = false
        state.health = 0
        XCTAssertFalse(state.isAlive)

        // Negative health (shouldn't happen but logic covers it)
        state.health = -10
        XCTAssertFalse(state.isAlive)
    }

    func testNeedsAttention() {
        // Healthy state
        state.hunger = 100
        state.happiness = 100
        state.hygiene = 100
        state.energy = 100
        state.isSick = false
        XCTAssertFalse(state.needsAttention)

        // Hunger
        state.hunger = 29
        XCTAssertTrue(state.needsAttention)
        state.hunger = 100

        // Happiness
        state.happiness = 29
        XCTAssertTrue(state.needsAttention)
        state.happiness = 100

        // Hygiene
        state.hygiene = 29
        XCTAssertTrue(state.needsAttention)
        state.hygiene = 100

        // Energy
        state.energy = 29
        XCTAssertTrue(state.needsAttention)
        state.energy = 100

        // Sick
        state.isSick = true
        XCTAssertTrue(state.needsAttention)
    }

    func testFormattedAge() {
        // Seconds
        state.age = 30
        XCTAssertEqual(state.formattedAge, "30 sec")

        state.age = 59
        XCTAssertEqual(state.formattedAge, "59 sec")

        // Minutes
        state.age = 60
        XCTAssertEqual(state.formattedAge, "1 min")

        state.age = 125 // 2 min 5 sec
        XCTAssertEqual(state.formattedAge, "2 min")

        state.age = 3599
        XCTAssertEqual(state.formattedAge, "59 min")

        // Hours
        state.age = 3600
        XCTAssertEqual(state.formattedAge, "1h 0m")

        state.age = 3665 // 1h 1m 5s
        XCTAssertEqual(state.formattedAge, "1h 1m")

        state.age = 7300 // 2h 1m 40s
        XCTAssertEqual(state.formattedAge, "2h 1m")
    }
}
