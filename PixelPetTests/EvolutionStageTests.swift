import XCTest
@testable import PixelPet

final class EvolutionStageTests: XCTestCase {

    func testSprite() {
        XCTAssertEqual(EvolutionStage.egg.sprite, "🥚")
        XCTAssertEqual(EvolutionStage.baby.sprite, "🐣")
        XCTAssertEqual(EvolutionStage.child.sprite, "🐥")
        XCTAssertEqual(EvolutionStage.teen.sprite, "🐤")
        XCTAssertEqual(EvolutionStage.adult.sprite, "🐔")
        XCTAssertEqual(EvolutionStage.adultHappy.sprite, "🦜")
        XCTAssertEqual(EvolutionStage.adultStrong.sprite, "🦅")
        XCTAssertEqual(EvolutionStage.adultNeglected.sprite, "🦆")
    }

    func testCanEat() {
        XCTAssertFalse(EvolutionStage.egg.canEat)
        XCTAssertTrue(EvolutionStage.baby.canEat)
        XCTAssertTrue(EvolutionStage.child.canEat)
        XCTAssertTrue(EvolutionStage.teen.canEat)
        XCTAssertTrue(EvolutionStage.adult.canEat)
    }

    func testCanPlay() {
        XCTAssertFalse(EvolutionStage.egg.canPlay)
        XCTAssertTrue(EvolutionStage.baby.canPlay)
        XCTAssertTrue(EvolutionStage.child.canPlay)
        XCTAssertTrue(EvolutionStage.teen.canPlay)
        XCTAssertTrue(EvolutionStage.adult.canPlay)
    }

    func testCanBeDisciplined() {
        XCTAssertFalse(EvolutionStage.egg.canBeDisciplined)
        XCTAssertFalse(EvolutionStage.baby.canBeDisciplined)
        XCTAssertTrue(EvolutionStage.child.canBeDisciplined)
        XCTAssertTrue(EvolutionStage.teen.canBeDisciplined)
        XCTAssertTrue(EvolutionStage.adult.canBeDisciplined)
    }

    func testCanTalk() {
        XCTAssertFalse(EvolutionStage.egg.canTalk)
        XCTAssertTrue(EvolutionStage.baby.canTalk)
        XCTAssertTrue(EvolutionStage.child.canTalk)
        XCTAssertTrue(EvolutionStage.teen.canTalk)
        XCTAssertTrue(EvolutionStage.adult.canTalk)
    }

    func testVocabularyLevel() {
        XCTAssertEqual(EvolutionStage.egg.vocabularyLevel, .none)
        XCTAssertEqual(EvolutionStage.baby.vocabularyLevel, .baby)
        XCTAssertEqual(EvolutionStage.child.vocabularyLevel, .child)
        XCTAssertEqual(EvolutionStage.teen.vocabularyLevel, .teen)
        XCTAssertEqual(EvolutionStage.adult.vocabularyLevel, .adult)
        XCTAssertEqual(EvolutionStage.adultHappy.vocabularyLevel, .adult)
    }

    func testIsAdult() {
        XCTAssertFalse(EvolutionStage.egg.isAdult)
        XCTAssertFalse(EvolutionStage.baby.isAdult)
        XCTAssertFalse(EvolutionStage.child.isAdult)
        XCTAssertFalse(EvolutionStage.teen.isAdult)

        XCTAssertTrue(EvolutionStage.adult.isAdult)
        XCTAssertTrue(EvolutionStage.adultHappy.isAdult)
        XCTAssertTrue(EvolutionStage.adultStrong.isAdult)
        XCTAssertTrue(EvolutionStage.adultNeglected.isAdult)
    }
}

// MARK: - Evolution Logic Tests

extension EvolutionStageTests {
    func testNextStage_Transitions() {
        let history = CareHistory() // Default history

        XCTAssertEqual(EvolutionStage.egg.nextStage(careHistory: history), .baby)
        XCTAssertEqual(EvolutionStage.baby.nextStage(careHistory: history), .child)
        XCTAssertEqual(EvolutionStage.child.nextStage(careHistory: history), .teen)

        // Adults should stay as they are
        XCTAssertEqual(EvolutionStage.adult.nextStage(careHistory: history), .adult)
        XCTAssertEqual(EvolutionStage.adultHappy.nextStage(careHistory: history), .adultHappy)
    }

    func testAdultForms() {
        // 1. Happy Adult
        // Conditions: avgHappiness > 70 && mistakes < 5
        var happyHistory = CareHistory()
        // Record enough stats to get avg > 70
        for _ in 0..<10 {
            happyHistory.recordStats(happiness: 100, hunger: 50)
        }
        XCTAssertGreaterThan(happyHistory.averageHappiness, 70)
        XCTAssertLessThan(happyHistory.mistakes, 5)

        XCTAssertEqual(EvolutionStage.teen.nextStage(careHistory: happyHistory), .adultHappy)

        // 2. Strong Adult
        // Conditions: avgHunger > 70 && disciplineActions > 10
        // (Must not match Happy conditions)

        var strongHistory = CareHistory()
        // Ensure average happiness is NOT > 70 to avoid Happy path
        for _ in 0..<10 {
            strongHistory.recordStats(happiness: 50, hunger: 100)
        }
        // Add discipline
        for _ in 0..<15 {
            strongHistory.recordDiscipline()
        }

        XCTAssertLessThan(strongHistory.averageHappiness, 70) // Fails Happy
        XCTAssertGreaterThan(strongHistory.averageHunger, 70)
        XCTAssertGreaterThan(strongHistory.disciplineActions, 10)

        XCTAssertEqual(EvolutionStage.teen.nextStage(careHistory: strongHistory), .adultStrong)

        // 3. Neglected Adult
        // Conditions: mistakes > 15
        var neglectedHistory = CareHistory()
        for _ in 0..<20 {
            neglectedHistory.recordNeglect()
        }
        XCTAssertGreaterThan(neglectedHistory.mistakes, 15)

        // Make sure it doesn't accidentally hit Strong (low discipline) or Happy (low happiness stats by default if empty?)
        // Empty stats avg is 50.
        XCTAssertEqual(EvolutionStage.teen.nextStage(careHistory: neglectedHistory), .adultNeglected)

        // 4. Default Adult
        // Conditions: None of the above
        var normalHistory = CareHistory()
        // Average stats (50/50), no mistakes, no discipline
        for _ in 0..<10 {
            normalHistory.recordStats(happiness: 50, hunger: 50)
        }

        XCTAssertEqual(EvolutionStage.teen.nextStage(careHistory: normalHistory), .adult)
    }

    func testAdultForms_Precedence() {
        // Happy vs Strong
        // High happiness (80), Low mistakes (0) -> Eligible for Happy
        // High hunger (80), High discipline (20) -> Eligible for Strong
        var superPetHistory = CareHistory()
        for _ in 0..<10 {
            superPetHistory.recordStats(happiness: 80, hunger: 80)
        }
        for _ in 0..<20 {
            superPetHistory.recordDiscipline()
        }

        // Should favor Happy because it's the first if-statement
        XCTAssertEqual(EvolutionStage.teen.nextStage(careHistory: superPetHistory), .adultHappy)

        // Strong vs Neglected
        // High hunger (80), High discipline (20) -> Eligible for Strong
        // High mistakes (20) -> Eligible for Neglected
        var mixedHistory = CareHistory()
        for _ in 0..<10 {
            mixedHistory.recordStats(happiness: 50, hunger: 80) // Happiness 50 fails Happy
        }
        for _ in 0..<20 {
            mixedHistory.recordDiscipline()
        }
        for _ in 0..<20 {
            mixedHistory.recordNeglect()
        }

        // Should favor Strong because it's checked before Neglected
        XCTAssertEqual(EvolutionStage.teen.nextStage(careHistory: mixedHistory), .adultStrong)
    }
}
