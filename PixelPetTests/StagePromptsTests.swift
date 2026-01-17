import XCTest
@testable import PixelPet

final class StagePromptsTests: XCTestCase {

    // MARK: - Prompt Generation Tests

    func testEggPrompt() {
        let memory = CreatureMemory()
        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .egg, memory: memory, state: state)

        XCTAssertEqual(prompt, "")
    }

    func testBabyPrompt() {
        let memory = CreatureMemory()
        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .baby, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("You are a baby creature"))
        XCTAssertTrue(prompt.contains("Peep!"))
    }

    func testChildPromptBasic() {
        let memory = CreatureMemory()
        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .child, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("You are a young creature"))
        XCTAssertTrue(prompt.contains("3-year-old child"))
    }

    func testChildPromptWithMemory() {
        var memory = CreatureMemory()
        memory.ownerName = "Alice"
        memory.creatureName = "Bob"
        memory.learnedWords = ["Cookie", "Ball"]

        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .child, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("Alice"))
        XCTAssertTrue(prompt.contains("Bob"))
        XCTAssertTrue(prompt.contains("Cookie, Ball"))
    }

    func testTeenPromptBasic() {
        let memory = CreatureMemory()
        let state = GameState.new // Neutral mood
        let prompt = StagePrompts.buildPrompt(for: .teen, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("teenage creature"))
        XCTAssertTrue(prompt.contains("neutral")) // Checks mood raw value is in prompt
    }

    func testTeenPromptWithContext() {
        var memory = CreatureMemory()
        memory.ownerName = "Dave"
        memory.favorites = ["Food": "Pizza"]

        // Mock some chat history if possible via memory but `recentContext` is likely private or computed from internal history
        // Assuming memory has history. Let's look at CreatureMemory definition in future if needed.
        // For now, we test exposed properties.

        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .teen, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("Dave"))
        XCTAssertTrue(prompt.contains("Food: Pizza"))
    }

    func testAdultPromptHappy() {
        let memory = CreatureMemory()
        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .adultHappy, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("cheerful and optimistic"))
    }

    func testAdultPromptStrong() {
        let memory = CreatureMemory()
        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .adultStrong, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("confident and determined"))
    }

    func testAdultPromptNeglected() {
        let memory = CreatureMemory()
        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .adultNeglected, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("guarded but still caring"))
    }

    func testAdultPromptWithTraits() {
        var memory = CreatureMemory()
        // Traits: playfulness, affection, sass, curiosity
        // Assuming defaults are 0.5. Let's set them.
        memory.personality.playfulness = 0.9
        memory.personality.affection = 0.1

        let state = GameState.new
        let prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("very playful"))
        XCTAssertTrue(prompt.contains("independent"))
    }
}
