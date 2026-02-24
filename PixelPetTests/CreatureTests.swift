import XCTest
@testable import PixelPet

final class CreatureTests: XCTestCase {

    // MARK: - EvolutionStage Tests

    func testEggToBaby() {
        let egg = EvolutionStage.egg
        let next = egg.nextStage(careHistory: CareHistory())
        XCTAssertEqual(next, .baby)
    }

    func testBabyToChild() {
        let baby = EvolutionStage.baby
        let next = baby.nextStage(careHistory: CareHistory())
        XCTAssertEqual(next, .child)
    }

    func testChildToTeen() {
        let child = EvolutionStage.child
        let next = child.nextStage(careHistory: CareHistory())
        XCTAssertEqual(next, .teen)
    }

    func testTeenToAdult() {
        let teen = EvolutionStage.teen

        // Default adult (balanced)
        XCTAssertEqual(teen.nextStage(careHistory: CareHistory()), .adult)
    }

    func testTeenToHappyAdult() {
        let teen = EvolutionStage.teen
        var history = CareHistory()

        // Simulate good care for happy adult
        // avgHappiness > 70 && mistakes < 5
        history.happinessSum = 800
        history.checkCount = 10 // avg = 80
        history.mistakes = 0

        XCTAssertEqual(teen.nextStage(careHistory: history), .adultHappy)
    }

    func testTeenToStrongAdult() {
        let teen = EvolutionStage.teen
        var history = CareHistory()

        // Simulate discipline for strong adult
        // avgHunger > 70 (kept full) && disciplineActions > 10
        // And ensure it doesn't trigger happy adult (needs avgHappiness <= 70 or mistakes >= 5)

        history.hungerSum = 800
        history.checkCount = 10 // avg = 80
        history.disciplineActions = 15

        // Make sure it doesn't qualify for happy (avg happiness 50 by default if sum is 0? Wait checkCount is 10)
        history.happinessSum = 600 // avg = 60 (<= 70)

        XCTAssertEqual(teen.nextStage(careHistory: history), .adultStrong)
    }

    func testTeenToNeglectedAdult() {
        let teen = EvolutionStage.teen
        var history = CareHistory()

        // mistakes > 15
        history.mistakes = 20

        // Even if happy/strong conditions met, check precedence
        // Code: Happy check first, then Strong, then Neglected.
        // So we must ensure it fails Happy and Strong.

        history.happinessSum = 500
        history.hungerSum = 500
        history.checkCount = 10

        XCTAssertEqual(teen.nextStage(careHistory: history), .adultNeglected)
    }

    func testAdultsDoNotEvolve() {
        let adults: [EvolutionStage] = [.adult, .adultHappy, .adultStrong, .adultNeglected]
        for adult in adults {
            XCTAssertEqual(adult.nextStage(careHistory: CareHistory()), adult)
        }
    }

    func testTeenToAdult_HappyButMistakes() {
        let teen = EvolutionStage.teen
        var history = CareHistory()

        // High happiness
        history.happinessSum = 1000
        history.checkCount = 10 // avg = 100

        // Too many mistakes for Happy (> 5)
        history.mistakes = 6

        // Should not be happy, should fall through to normal adult (assuming not strong/neglected)
        XCTAssertEqual(teen.nextStage(careHistory: history), .adult)
    }

    func testTeenToAdult_StrongButNeglected() {
        let teen = EvolutionStage.teen
        var history = CareHistory()

        // Strong conditions
        history.hungerSum = 1000
        history.checkCount = 10 // avg = 100
        history.disciplineActions = 15

        // Neglected condition (> 15 mistakes)
        history.mistakes = 20

        // Strong check comes BEFORE Neglected check in determineAdultForm
        XCTAssertEqual(teen.nextStage(careHistory: history), .adultStrong)
    }

    func testEvolutionDates() {
        XCTAssertEqual(EvolutionStage.egg.duration, 30)
        XCTAssertEqual(EvolutionStage.baby.duration, 120)
        XCTAssertEqual(EvolutionStage.child.duration, 300)
        XCTAssertEqual(EvolutionStage.teen.duration, 600)
        XCTAssertNil(EvolutionStage.adult.duration)
    }

    // MARK: - Mood Tests

    func testMoodSleeping() {
        var state = GameState.new
        state.isSleeping = true
        XCTAssertEqual(Mood.from(state: state), .sleeping)
    }

    func testMoodSick() {
        var state = GameState.new
        state.isSick = true
        XCTAssertEqual(Mood.from(state: state), .sick)
    }

    func testMoodHungry() {
        var state = GameState.new
        state.hunger = 10 // < 20
        XCTAssertEqual(Mood.from(state: state), .hungry)
    }

    func testMoodSad() {
        var state = GameState.new
        state.happiness = 10 // < 20
        XCTAssertEqual(Mood.from(state: state), .sad)
    }

    func testMoodExcited() {
        var state = GameState.new
        state.happiness = 95 // > 90
        XCTAssertEqual(Mood.from(state: state), .excited)
    }

    func testMoodHappy() {
        var state = GameState.new
        state.happiness = 80 // > 70
        state.hunger = 80 // > 60
        XCTAssertEqual(Mood.from(state: state), .happy)
    }

    func testMoodAngry() {
        var state = GameState.new
        state.discipline = 10 // < 20
        // Not sick, hungry, sad, excited, or happy
        state.happiness = 50
        state.hunger = 50

        // Random roll > 0.7 triggers angry
        XCTAssertEqual(Mood.from(state: state, randomRoll: 0.8), .angry)

        // Random roll <= 0.7 triggers neutral
        XCTAssertEqual(Mood.from(state: state, randomRoll: 0.5), .neutral)
    }

    func testMoodNeutral() {
        var state = GameState.new
        state.happiness = 50
        state.hunger = 50
        state.discipline = 50 // Avoid angry check
        XCTAssertEqual(Mood.from(state: state), .neutral)
    }
}
