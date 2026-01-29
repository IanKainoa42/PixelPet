import XCTest
@testable import PixelPet

final class EvolutionStageTests: XCTestCase {

    // MARK: - canEat Tests

    func testCanEat() {
        // Eggs cannot eat
        XCTAssertFalse(EvolutionStage.egg.canEat)

        // Everyone else can
        XCTAssertTrue(EvolutionStage.baby.canEat)
        XCTAssertTrue(EvolutionStage.child.canEat)
        XCTAssertTrue(EvolutionStage.teen.canEat)
        XCTAssertTrue(EvolutionStage.adult.canEat)
        XCTAssertTrue(EvolutionStage.adultHappy.canEat)
        XCTAssertTrue(EvolutionStage.adultStrong.canEat)
        XCTAssertTrue(EvolutionStage.adultNeglected.canEat)
    }

    // MARK: - canPlay Tests

    func testCanPlay() {
        // Eggs cannot play
        XCTAssertFalse(EvolutionStage.egg.canPlay)

        // Everyone else can
        XCTAssertTrue(EvolutionStage.baby.canPlay)
        XCTAssertTrue(EvolutionStage.child.canPlay)
        XCTAssertTrue(EvolutionStage.teen.canPlay)
        XCTAssertTrue(EvolutionStage.adult.canPlay)
        XCTAssertTrue(EvolutionStage.adultHappy.canPlay)
        XCTAssertTrue(EvolutionStage.adultStrong.canPlay)
        XCTAssertTrue(EvolutionStage.adultNeglected.canPlay)
    }

    // MARK: - canBeDisciplined Tests

    func testCanBeDisciplined() {
        // Eggs and Babies cannot be disciplined
        XCTAssertFalse(EvolutionStage.egg.canBeDisciplined)
        XCTAssertFalse(EvolutionStage.baby.canBeDisciplined)

        // Child and older can
        XCTAssertTrue(EvolutionStage.child.canBeDisciplined)
        XCTAssertTrue(EvolutionStage.teen.canBeDisciplined)
        XCTAssertTrue(EvolutionStage.adult.canBeDisciplined)
        XCTAssertTrue(EvolutionStage.adultHappy.canBeDisciplined)
        XCTAssertTrue(EvolutionStage.adultStrong.canBeDisciplined)
        XCTAssertTrue(EvolutionStage.adultNeglected.canBeDisciplined)
    }

    // MARK: - canTalk Tests

    func testCanTalk() {
        // Eggs cannot talk
        XCTAssertFalse(EvolutionStage.egg.canTalk)

        // Babies and older can talk (baby talk counts)
        XCTAssertTrue(EvolutionStage.baby.canTalk)
        XCTAssertTrue(EvolutionStage.child.canTalk)
        XCTAssertTrue(EvolutionStage.teen.canTalk)
        XCTAssertTrue(EvolutionStage.adult.canTalk)
        XCTAssertTrue(EvolutionStage.adultHappy.canTalk)
        XCTAssertTrue(EvolutionStage.adultStrong.canTalk)
        XCTAssertTrue(EvolutionStage.adultNeglected.canTalk)
    }

    // MARK: - Vocabulary Level Tests

    func testVocabularyLevel() {
        XCTAssertEqual(EvolutionStage.egg.vocabularyLevel, .none)
        XCTAssertEqual(EvolutionStage.baby.vocabularyLevel, .baby)
        XCTAssertEqual(EvolutionStage.child.vocabularyLevel, .child)
        XCTAssertEqual(EvolutionStage.teen.vocabularyLevel, .teen)

        // Adults have adult vocabulary
        XCTAssertEqual(EvolutionStage.adult.vocabularyLevel, .adult)
        XCTAssertEqual(EvolutionStage.adultHappy.vocabularyLevel, .adult)
        XCTAssertEqual(EvolutionStage.adultStrong.vocabularyLevel, .adult)
        XCTAssertEqual(EvolutionStage.adultNeglected.vocabularyLevel, .adult)
    }

    // MARK: - isAdult Tests

    func testIsAdult() {
        // Non-adults
        XCTAssertFalse(EvolutionStage.egg.isAdult)
        XCTAssertFalse(EvolutionStage.baby.isAdult)
        XCTAssertFalse(EvolutionStage.child.isAdult)
        XCTAssertFalse(EvolutionStage.teen.isAdult)

        // Adults
        XCTAssertTrue(EvolutionStage.adult.isAdult)
        XCTAssertTrue(EvolutionStage.adultHappy.isAdult)
        XCTAssertTrue(EvolutionStage.adultStrong.isAdult)
        XCTAssertTrue(EvolutionStage.adultNeglected.isAdult)
    }
}
