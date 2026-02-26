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

    func testFilter_BabyStage_ContextSleep() {
        let input = "I am so tired"
        let result = VocabularyFilter.filter(input, for: .baby)
        XCTAssertEqual(result, "Sleepy... 💤")
    }

    func testFilter_BabyStage_ContextNo() {
        let input = "No, don't do that"
        let result = VocabularyFilter.filter(input, for: .baby)
        XCTAssertEqual(result, "No no! 😤")
    }

    func testFilter_BabyStage_ContextYes() {
        let input = "Yes, I am happy"
        let result = VocabularyFilter.filter(input, for: .baby)
        XCTAssertEqual(result, "Yay! ✨")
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

    func testFilter_ChildStage_MoreSimplifications() {
        let replacements = [
            ("Therefore", "so"),
            ("Consequently", "so"),
            ("Furthermore", "and"),
            ("Fantastic", "super cool"),
            ("Unfortunately", "oh no")
        ]

        for (complex, expected) in replacements {
            let result = VocabularyFilter.filter(complex + " it happened", for: .child)
            XCTAssertTrue(result.lowercased().contains(expected.lowercased()), "Should replace '\(complex)' with '\(expected)'")
        }
    }

    func testFilter_ChildStage_RemovesTooComplexWords() {
        let input = "This is essentially good"
        let result = VocabularyFilter.filter(input, for: .child)
        XCTAssertFalse(result.contains("essentially"), "Should remove 'essentially'")
        XCTAssertTrue(result.contains("good"), "Should keep simple words")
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

    func testFilter_ChildStage_MixedCaseReplacements() {
        let input = "HOWEVER I am hungry"
        let result = VocabularyFilter.filter(input, for: .child)
        XCTAssertTrue(result.contains("but"), "Should replace 'HOWEVER' with 'but'")
    }

    func testFilter_ChildStage_Empty() {
        let input = ""
        let result = VocabularyFilter.filter(input, for: .child)
        XCTAssertEqual(result, "")
    }

    func testFilter_ChildStage_Whitespace() {
        let input = "   "
        let result = VocabularyFilter.filter(input, for: .child)
        XCTAssertEqual(result, "")
    }

    func testFilter_ChildStage_MultipleSimplifications_SinglePass() {
        // This tests the regex single-pass logic with multiple replacements
        // "Therefore" -> "so", "However" -> "but"
        let input = "Therefore I went. However it rained."
        let result = VocabularyFilter.filter(input, for: .child)
        XCTAssertTrue(result.lowercased().contains("so i went"), "Should replace 'Therefore'")
        XCTAssertTrue(result.lowercased().contains("but it rained"), "Should replace 'However'")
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

    func testBabify_MixedCase() {
        let input = "LoVe"
        let result = VocabularyFilter.babify(input)
        XCTAssertEqual(result, "wuv")
    }

    // MARK: - New Exhaustive Tests

    func testFilter_ChildStage_Replacements_Exhaustive() {
        let replacements = [
            ("therefore", "so"), ("however", "but"), ("consequently", "so"),
            ("furthermore", "and"), ("nevertheless", "but"), ("perhaps", "maybe"),
            ("approximately", "about"), ("certainly", "yes"), ("definitely", "yes yes"),
            ("absolutely", "yes yes"), ("unfortunately", "oh no"), ("excellent", "super good"),
            ("wonderful", "really good"), ("fantastic", "super cool"), ("magnificent", "so cool")
        ]

        for (complex, simple) in replacements {
            let input = "\(complex) it is"
            let result = VocabularyFilter.filter(input, for: .child)
            XCTAssertTrue(result.lowercased().contains(simple), "Should replace \(complex) with \(simple)")
        }
    }

    func testFilter_ChildStage_ComplexWordsSet_Exhaustive() {
        // Test a sample of childComplexWords to ensure removal logic works
        let words = [
            "specifically", "fundamentally", "ultimately", "relatively",
            "accordingly", "subsequently", "particularly", "essentially"
        ]

        for word in words {
            let input = "This is \(word) cool"
            let result = VocabularyFilter.filter(input, for: .child)
            XCTAssertFalse(result.lowercased().contains(word), "Should remove '\(word)'")
            XCTAssertTrue(result.contains("cool"), "Should keep other words")
        }
    }

    func testFilter_ChildStage_EmbeddedWords() {
        // babify replaces "love" with "wuv"
        let input = "clover"
        let result = VocabularyFilter.babify(input)
        XCTAssertTrue(result.contains("cwuvr"), "babify should replace substrings currently")

        // child filter replaces "however" with "but"
        let childInput = "Showever"
        let childResult = VocabularyFilter.filter(childInput, for: .child)
        XCTAssertTrue(childResult.lowercased().contains("sbut"), "Child filter should replace substrings currently")
    }

    func testFilter_ChildStage_Punctuation() {
        let input = "However, I am hungry!"
        let result = VocabularyFilter.filter(input, for: .child)
        // Should preserve punctuation around replacement
        XCTAssertTrue(result.lowercased().contains("but,"), "Should handle punctuation around replacements")
    }
}
