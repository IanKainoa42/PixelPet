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
