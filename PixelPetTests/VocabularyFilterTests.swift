import XCTest
@testable import PixelPet

final class VocabularyFilterTests: XCTestCase {

    // MARK: - Egg Stage Tests

    func testFilter_EggStage_ReturnsEmptyString() {
        let input = "Hello world"
        let result = VocabularyFilter.filter(input, for: .egg)
        XCTAssertEqual(result, "", "Egg stage should always return empty string")
    }

    // MARK: - Baby Stage Tests

    func testFilter_BabyStage_SimpleBabyWords_ReturnsCleanedWords() {
        let input = "Peep mama!"
        let result = VocabularyFilter.filter(input, for: .baby)
        XCTAssertTrue(result.contains("Peep"), "Should contain allowed baby word")
        XCTAssertTrue(result.contains("mama"), "Should contain allowed baby word")
    }

    func testFilter_BabyStage_ContextHungry_ReturnsHungryPhrase() {
        let input = "I want food please"
        let result = VocabularyFilter.filter(input, for: .baby)
        XCTAssertEqual(result, "Hungwy! 😫")
    }

    func testFilter_BabyStage_ContextPlay_ReturnsHappyPhrase() {
        let input = "Let's play and have fun"
        let result = VocabularyFilter.filter(input, for: .baby)
        XCTAssertEqual(result, "Yay yay! 🎉")
    }

    func testFilter_BabyStage_UnknownContext_ReturnsPeep() {
        let input = "Complex philosophy discussion"
        let result = VocabularyFilter.filter(input, for: .baby)
        XCTAssertEqual(result, "Peep peep! 🐣")
    }

    // MARK: - Child Stage Tests

    func testFilter_ChildStage_SimplifiesComplexWords() {
        let input = "However I am hungry"
        let result = VocabularyFilter.filter(input, for: .child)
        XCTAssertTrue(result.lowercased().contains("but"), "Should replace 'However' with 'but'")
    }

    func testFilter_ChildStage_RemovesTooComplexWords() {
        let input = "This is essentially good"
        let result = VocabularyFilter.filter(input, for: .child)
        XCTAssertFalse(result.contains("essentially"), "Should remove 'essentially'")
        XCTAssertTrue(result.contains("good"), "Should keep simple words")
    }

    func testSimplifyForChild_AllReplacements() {
        // Map of input -> expected substring
        let testCases: [String: String] = [
            "therefore": "so",
            "however": "but",
            "consequently": "so",
            "furthermore": "and",
            "nevertheless": "but",
            "perhaps": "maybe",
            "approximately": "about",
            "certainly": "yes",
            "definitely": "yes yes",
            "absolutely": "yes yes",
            "unfortunately": "oh no",
            "excellent": "super good",
            "wonderful": "really good",
            "fantastic": "super cool",
            "magnificent": "so cool"
        ]

        for (input, expected) in testCases {
            // Embed in a sentence to ensure context replacement works
            let sentence = "It is \(input) true."
            let result = VocabularyFilter.filter(sentence, for: .child)

            XCTAssertTrue(result.lowercased().contains(expected.lowercased()),
                          "Should replace '\(input)' with '\(expected)'. Result was: \(result)")
        }
    }

    // MARK: - Adult Stage Tests

    func testFilter_AdultStage_ReturnsOriginalText() {
        let input = "I am contemplating the universe."
        let result = VocabularyFilter.filter(input, for: .adult)
        XCTAssertEqual(result, input, "Adult stage should return text as is")
    }

    // MARK: - Babify Helper Tests

    func testBabify_TransformsWords() {
        let input = "I really love water"
        let result = VocabularyFilter.babify(input)
        XCTAssertTrue(result.contains("weally"))
        XCTAssertTrue(result.contains("wuv"))
        XCTAssertTrue(result.contains("wa-wa"))
    }

    func testBabify_Exhaustive() {
        // Test all defined replacements
        let input = "love hungry little please sorry really water"
        let result = VocabularyFilter.babify(input)

        XCTAssertTrue(result.contains("wuv"))
        XCTAssertTrue(result.contains("hungwy"))
        XCTAssertTrue(result.contains("wittle"))
        XCTAssertTrue(result.contains("pwease"))
        XCTAssertTrue(result.contains("sowwy"))
        XCTAssertTrue(result.contains("weally"))
        XCTAssertTrue(result.contains("wa-wa"))
    }

    func testFilter_ChildStage_LimitsLength() {
        // Create 3 sentences
        let input = "Sentence one. Sentence two. Sentence three."
        let result = VocabularyFilter.filter(input, for: .child)

        // Should be truncated to 2 sentences
        let sentences = result.components(separatedBy: ". ")
        // Logic might vary slightly based on splitting, but essentially check content
        XCTAssertTrue(result.contains("Sentence one"))
        XCTAssertTrue(result.contains("Sentence two"))
        XCTAssertFalse(result.contains("Sentence three"))

        // Should ensure punctuation
        XCTAssertTrue(result.hasSuffix("!") || result.hasSuffix("."))
    }
}
