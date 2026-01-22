import XCTest
@testable import PixelPet

class ViewStateTests: XCTestCase {

    // MARK: - StatsBarViewState Tests

    func testStatsBarViewStateInitialization() {
        let state = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 90)
        XCTAssertEqual(state.lives, 3)
        XCTAssertEqual(state.energy, 80)
        XCTAssertEqual(state.training, 50)
        XCTAssertEqual(state.health, 90)
    }

    func testStatsBarViewStateEquality() {
        let state1 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 90)
        let state2 = StatsBarViewState(lives: 3, energy: 80, training: 50, health: 90)
        let state3 = StatsBarViewState(lives: 2, energy: 80, training: 50, health: 90)

        XCTAssertEqual(state1, state2)
        XCTAssertNotEqual(state1, state3)
    }

    func testStatsBarViewStateIgnoresUnrelatedChanges() {
        // This test simulates how Equatable helps performance.
        // If we were passing the whole GameState, any change (e.g. hygiene) would trigger a re-render.
        // By using a separate struct, we ensure that changes to hygiene do not affect StatsBarViewState equality.

        var gameState = GameState()
        gameState.lives = 3
        gameState.energy = 80
        gameState.training = 50
        gameState.health = 90
        gameState.hygiene = 50 // Unrelated

        let viewState1 = StatsBarViewState(
            lives: gameState.lives,
            energy: Int(gameState.energy),
            training: Int(gameState.training),
            health: Int(gameState.health)
        )

        // Mutate unrelated property in GameState
        gameState.hygiene = 60

        let viewState2 = StatsBarViewState(
            lives: gameState.lives,
            energy: Int(gameState.energy),
            training: Int(gameState.training),
            health: Int(gameState.health)
        )

        // View states should be equal
        XCTAssertEqual(viewState1, viewState2)

        // Mutate related property
        gameState.energy = 81

        let viewState3 = StatsBarViewState(
            lives: gameState.lives,
            energy: Int(gameState.energy),
            training: Int(gameState.training),
            health: Int(gameState.health)
        )

        XCTAssertNotEqual(viewState1, viewState3)
    }

    // MARK: - CreatureViewState Tests

    func testCreatureViewStateEquality() {
        let state1 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        let state2 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        // Change one property (speech)
        let state3 = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        XCTAssertEqual(state1, state2)
        XCTAssertNotEqual(state1, state3)
    }

    func testCreatureViewStateIgnoresUnrelatedChanges() {
        var gameState = GameState()
        gameState.stage = .child
        gameState.isSleeping = false
        gameState.isDead = false
        gameState.isSick = false
        // Mood is derived or separate, assuming simple mapping here

        let viewState1 = CreatureViewState(
            speech: "Test",
            stage: gameState.stage,
            mood: .neutral,
            isSleeping: gameState.isSleeping,
            isDead: gameState.isDead,
            isSick: gameState.isSick
        )

        // Change unrelated property (e.g. hunger)
        gameState.hunger = 20

        let viewState2 = CreatureViewState(
            speech: "Test",
            stage: gameState.stage,
            mood: .neutral,
            isSleeping: gameState.isSleeping,
            isDead: gameState.isDead,
            isSick: gameState.isSick
        )

        XCTAssertEqual(viewState1, viewState2)

        // Change related property
        gameState.isSleeping = true

        let viewState3 = CreatureViewState(
            speech: "Test",
            stage: gameState.stage,
            mood: .neutral,
            isSleeping: gameState.isSleeping,
            isDead: gameState.isDead,
            isSick: gameState.isSick
        )

        XCTAssertNotEqual(viewState1, viewState3)
    }
}
