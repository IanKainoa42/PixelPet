import XCTest
@testable import PixelPet

final class VocabularyFilterEdgeCaseTests: XCTestCase {

    // MARK: - Sentence Splitting Tests

    func testFilter_ChildStage_SplitsOnExclamation() {
        let input = "One! Two! Three! Four!"
        // Without fix, this will fail or return the full string
        // We expect it to truncate after 2 sentences
        let result = VocabularyFilter.filter(input, for: .child)

        let sentences = result.components(separatedBy: "!")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        // If logic is correct, it should have at most 2 sentences.
        // The current logic only splits on ". ", so it returns "One! Two! Three! Four!" (1 sentence).
        // The fix should make it return "One! Two!"
        XCTAssertLessThanOrEqual(sentences.count, 2, "Should limit to 2 sentences even with exclamation marks")
    }

    func testFilter_ChildStage_SplitsOnQuestion() {
        let input = "Who? What? Where? When?"
        let result = VocabularyFilter.filter(input, for: .child)

        let sentences = result.components(separatedBy: "?")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        XCTAssertLessThanOrEqual(sentences.count, 2, "Should limit to 2 sentences even with question marks")
    }

    func testFilter_ChildStage_MixedDelimiters() {
        let input = "Hello. How are you? I am fine! Good."
        let result = VocabularyFilter.filter(input, for: .child)

        // Should be limited to 2 sentences
        // With current logic, it splits on ". ", so "Hello" is one, "How are you? I am fine! Good." is another (because no ". " after "?").
        // Wait, "How are you?" doesn't have a space after "?". Or maybe it does?
        // The input has spaces.
        // Current logic: splits "Hello. How are you? I am fine! Good." -> ["Hello", "How are you? I am fine! Good."] -> count 2.
        // So this might pass accidentally depending on exactly where the ". " is.
        // Let's refine the test case to fail with current logic.
        // Input: "First. Second! Third. Fourth."
        // Current logic: ["First", "Second! Third", "Fourth"] -> 3 parts.
        // Prefix(2) -> "First. Second! Third."
        // Wait, join uses ". ". So "First. Second! Third."
        // That is technically 3 sentences if split by punctuation.

        // Let's use standard punctuation counting.
        let sentenceCount = result.unicodeScalars.filter { CharacterSet(charactersIn: ".?!").contains($0) }.count
        XCTAssertLessThanOrEqual(sentenceCount, 2, "Should have at most 2 end-of-sentence punctuation marks")
    }

    // MARK: - Performance Tests

    func testFilter_Performance_LargeInput() {
        let input = String(repeating: "Hello world. ", count: 1000)

        measure {
            _ = VocabularyFilter.filter(input, for: .child)
        }
    }

    func testBabify_Performance_LargeInput() {
        let input = String(repeating: "I really love water. ", count: 1000)

        measure {
            _ = VocabularyFilter.babify(input)
        }
    }
}
