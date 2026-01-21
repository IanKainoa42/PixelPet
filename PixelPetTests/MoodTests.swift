import XCTest
@testable import PixelPet

final class MoodTests: XCTestCase {

    func testMood_Sleeping() {
        var state = GameState()
        state.isSleeping = true
        XCTAssertEqual(Mood.from(state: state), .sleeping)
    }

    func testMood_Sick() {
        var state = GameState()
        state.isSick = true
        // Ensure not sleeping so sick takes precedence
        state.isSleeping = false
        XCTAssertEqual(Mood.from(state: state), .sick)
    }

    func testMood_Hungry() {
        var state = GameState()
        state.hunger = 10
        state.happiness = 50 // Not sad
        XCTAssertEqual(Mood.from(state: state), .hungry)
    }

    func testMood_Sad() {
        var state = GameState()
        state.hunger = 50 // Not hungry
        state.happiness = 10
        XCTAssertEqual(Mood.from(state: state), .sad)
    }

    func testMood_Excited() {
        var state = GameState()
        state.happiness = 95
        state.hunger = 50
        XCTAssertEqual(Mood.from(state: state), .excited)
    }

    func testMood_Happy() {
        var state = GameState()
        state.happiness = 80 // > 70
        state.hunger = 70 // > 60
        // Ensure not excited (> 90)
        XCTAssertEqual(Mood.from(state: state), .happy)
    }

    func testMood_Angry() {
        var state = GameState()
        state.happiness = 50 // Neutralish
        state.hunger = 50 // Neutralish
        state.discipline = 10 // < 20

        // Random > 0.7 -> Angry
        XCTAssertEqual(Mood.from(state: state, randomRoll: 0.8), .angry)

        // Random <= 0.7 -> Neutral
        XCTAssertEqual(Mood.from(state: state, randomRoll: 0.5), .neutral)
    }

    func testMood_Neutral() {
        var state = GameState()
        state.happiness = 50
        state.hunger = 50
        state.discipline = 50 // Not low discipline

        XCTAssertEqual(Mood.from(state: state), .neutral)
    }

    func testMood_Priorities() {
        // Sleeping overrides everything
        var state = GameState()
        state.isSleeping = true
        state.isSick = true
        state.hunger = 0
        state.happiness = 0
        XCTAssertEqual(Mood.from(state: state), .sleeping)

        // Sick overrides hunger/sadness
        state.isSleeping = false
        XCTAssertEqual(Mood.from(state: state), .sick)

        // Hunger overrides sadness
        state.isSick = false
        state.hunger = 10
        state.happiness = 10
        XCTAssertEqual(Mood.from(state: state), .hungry)
    }

    func testMood_EntropyStability() {
        var state = GameState()
        state.happiness = 50
        state.hunger = 50
        state.discipline = 10 // Low discipline, prone to random anger

        // Case 1: High entropy -> Angry
        state.moodEntropy = 0.8
        XCTAssertEqual(Mood.from(state: state), .angry)

        // Verify it stays angry if entropy is same (simulating re-renders within same tick)
        XCTAssertEqual(Mood.from(state: state), .angry)

        // Case 2: Low entropy -> Neutral
        state.moodEntropy = 0.5
        XCTAssertEqual(Mood.from(state: state), .neutral)

        // Verify it stays neutral
        XCTAssertEqual(Mood.from(state: state), .neutral)

        // Case 3: Explicit override still works
        XCTAssertEqual(Mood.from(state: state, randomRoll: 0.9), .angry)
    }
}
