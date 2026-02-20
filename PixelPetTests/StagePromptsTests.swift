import XCTest
@testable import PixelPet

final class StagePromptsTests: XCTestCase {

    // MARK: - Egg Stage

    func testBuildPrompt_Egg() {
        let memory = CreatureMemory()
        let state = GameState()

        let prompt = StagePrompts.buildPrompt(for: .egg, memory: memory, state: state)

        XCTAssertEqual(prompt, "")
    }

    // MARK: - Baby Stage

    func testBuildPrompt_Baby() {
        let memory = CreatureMemory()
        let state = GameState()

        let prompt = StagePrompts.buildPrompt(for: .baby, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("You are a baby creature"))
        XCTAssertTrue(prompt.contains("Peep!"))
        XCTAssertTrue(prompt.contains("Mama!"))
    }

    // MARK: - Child Stage

    func testBuildPrompt_Child_Basic() {
        let memory = CreatureMemory()
        let state = GameState()

        let prompt = StagePrompts.buildPrompt(for: .child, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("You are a young creature"))
        XCTAssertTrue(prompt.contains("3-year-old child"))
    }

    func testBuildPrompt_Child_WithMemory() {
        var memory = CreatureMemory()
        memory.ownerName = "Jules"
        memory.creatureName = "Spot"
        memory.learnWord("Cookie")

        let state = GameState()

        let prompt = StagePrompts.buildPrompt(for: .child, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("Your owner's name is: Jules"))
        XCTAssertTrue(prompt.contains("Your name is: Spot"))
        XCTAssertTrue(prompt.contains("Words you've learned: cookie"))
    }

    // MARK: - Teen Stage

    func testBuildPrompt_Teen_Moods() {
        let memory = CreatureMemory()
        var state = GameState()

        // Test Happy/Excited mood
        state.happiness = 100
        state.hunger = 100
        let promptHappy = StagePrompts.buildPrompt(for: .teen, memory: memory, state: state)
        XCTAssertTrue(promptHappy.contains("YOUR CURRENT MOOD: excited") || promptHappy.contains("YOUR CURRENT MOOD: happy"))

        // Test Hungry mood
        state.happiness = 50
        state.hunger = 0
        let promptHungry = StagePrompts.buildPrompt(for: .teen, memory: memory, state: state)
        XCTAssertTrue(promptHungry.contains("YOUR CURRENT MOOD: hungry"))
    }

    func testBuildPrompt_Teen_Details() {
        var memory = CreatureMemory()
        memory.favorites["food"] = "pizza"
        memory.recordEvent("Went to the park", importance: 3)

        let state = GameState()

        let prompt = StagePrompts.buildPrompt(for: .teen, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("You are a teenage creature"))
        XCTAssertTrue(prompt.contains("food: pizza"))
        XCTAssertTrue(prompt.contains("Went to the park"))
    }

    // MARK: - Adult Stage

    func testBuildPrompt_Adult_Personality() {
        let memory = CreatureMemory()
        let state = GameState()

        // Happy Adult
        let promptHappy = StagePrompts.buildPrompt(for: .adultHappy, memory: memory, state: state)
        XCTAssertTrue(promptHappy.contains("cheerful and optimistic"))

        // Strong Adult
        let promptStrong = StagePrompts.buildPrompt(for: .adultStrong, memory: memory, state: state)
        XCTAssertTrue(promptStrong.contains("confident and determined"))

        // Neglected Adult
        let promptNeglected = StagePrompts.buildPrompt(for: .adultNeglected, memory: memory, state: state)
        XCTAssertTrue(promptNeglected.contains("guarded but still caring"))
    }

    func testBuildPrompt_Adult_Traits() {
        var memory = CreatureMemory()
        // Very playful
        memory.personality.playfulness = 0.9

        let state = GameState()

        let prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("very playful"))
    }

    func testBuildPrompt_Adult_FullContext() {
        var memory = CreatureMemory()
        memory.ownerName = "Owner"
        memory.creatureName = "Pet"
        memory.recordConversation(user: "Hello", creature: "Hi")

        let state = GameState()

        let prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)

        XCTAssertTrue(prompt.contains("Owner's name: Owner"))
        XCTAssertTrue(prompt.contains("Your name: Pet"))
        XCTAssertTrue(prompt.contains("Recent conversation"))
        XCTAssertTrue(prompt.contains("User: Hello"))
    }

    // MARK: - New Exhaustive Tests

    func testBuildPrompt_Adult_PersonalityTraits_Exhaustive() {
        let state = GameState()

        // 1. High Affection
        var memory = CreatureMemory()
        memory.personality.affection = 0.9
        var prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)
        XCTAssertTrue(prompt.contains("extremely loving"), "Should describe high affection")

        // 2. Low Affection
        memory.personality.affection = 0.1
        prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)
        XCTAssertTrue(prompt.contains("a bit independent"), "Should describe low affection")

        // 3. High Sass
        memory = CreatureMemory()
        memory.personality.sass = 0.8
        prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)
        XCTAssertTrue(prompt.contains("sassy and witty"), "Should describe high sass")

        // 4. High Curiosity
        memory = CreatureMemory()
        memory.personality.curiosity = 0.9
        prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)
        XCTAssertTrue(prompt.contains("endlessly curious"), "Should describe high curiosity")

        // 5. Low Playfulness
        memory = CreatureMemory()
        memory.personality.playfulness = 0.1
        prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)
        XCTAssertTrue(prompt.contains("more serious"), "Should describe low playfulness")

        // 6. Combination
        memory = CreatureMemory()
        memory.personality.affection = 0.9
        memory.personality.curiosity = 0.9
        prompt = StagePrompts.buildPrompt(for: .adult, memory: memory, state: state)
        XCTAssertTrue(prompt.contains("extremely loving"), "Should contain affection trait")
        XCTAssertTrue(prompt.contains("endlessly curious"), "Should contain curiosity trait")
    }
}
