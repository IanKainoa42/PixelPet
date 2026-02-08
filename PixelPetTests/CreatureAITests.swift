import XCTest
@testable import PixelPet

/// Mock LLM Service for testing
actor MockLLMService: LLMServiceProtocol {
    var shouldFail = false
    var shouldBeAvailable = true
    var responseToReturn = "Mock response"

    func generate(system: String, user: String) async throws -> String {
        if shouldFail {
            throw LLMError.serverError(statusCode: 500)
        }
        return responseToReturn
    }

    func isAvailable() async -> Bool {
        return shouldBeAvailable
    }
}

@MainActor
final class CreatureAITests: XCTestCase {

    var creatureAI: CreatureAI!
    var mockLLM: MockLLMService!
    var state: GameState!

    override func setUp() async throws {
        try await super.setUp()
        // Clear persistence for MemoryManager
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")

        mockLLM = MockLLMService()
        creatureAI = CreatureAI(llmService: mockLLM)
        state = GameState()
    }

    override func tearDown() async throws {
        creatureAI = nil
        mockLLM = nil
        state = nil
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")
        try await super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInitialization_ChecksAvailability() async {
        // Mock is available by default
        await creatureAI.checkLLMAvailability()
        XCTAssertTrue(creatureAI.isLLMAvailable)

        // Make mock unavailable
        await mockLLM.setAvailability(false)
        await creatureAI.checkLLMAvailability()
        XCTAssertFalse(creatureAI.isLLMAvailable)
    }

    // MARK: - Response Tests

    func testRespond_Egg() async {
        let response = await creatureAI.respond(to: "Hello", stage: .egg, state: state)
        XCTAssertEqual(response, "")
        XCTAssertNil(creatureAI.currentSpeech)
    }

    func testRespond_LLMSuccess() async {
        await mockLLM.setResponse("Hello from LLM")

        let response = await creatureAI.respond(to: "Hi", stage: .adult, state: state)

        XCTAssertEqual(response, "Hello from LLM")
        XCTAssertEqual(creatureAI.currentSpeech, "Hello from LLM")

        // Check memory recorded conversation
        XCTAssertEqual(creatureAI.memoryManager.memory.recentConversations.last?.userMessage, "Hi")
        XCTAssertEqual(creatureAI.memoryManager.memory.recentConversations.last?.creatureResponse, "Hello from LLM")
    }

    func testRespond_LLMFailure_Fallback() async {
        await mockLLM.setShouldFail(true)

        // Adult fallback for "name"
        let response = await creatureAI.respond(to: "What is your name?", stage: .adult, state: state)

        // Should be fallback response
        XCTAssertTrue(response.contains("I don't have a name yet"))
    }

    func testRespond_LLMUnavailable_Fallback() async {
        await mockLLM.setAvailability(false)
        await creatureAI.checkLLMAvailability()

        // Adult fallback for "play"
        let response = await creatureAI.respond(to: "Let's play a game", stage: .adult, state: state)

        XCTAssertTrue(response.contains("I'd love to play"))
    }

    func testRespond_VocabularyFilter() async {
        // Baby filter applied?
        await mockLLM.setResponse("I am a complex being with thoughts")

        // Baby filter is aggressive
        let response = await creatureAI.respond(to: "Hi", stage: .baby, state: state)

        // Should not be the complex sentence
        XCTAssertNotEqual(response, "I am a complex being with thoughts")
        // Should be something simpler or filtered (VocabularyFilter implementation dependent, but likely replaces with baby noises or simplified words)
        // Since we don't know exact filter implementation here, we just check it changed.
    }

    // MARK: - Spontaneous Speech Tests

    func testSpontaneousSpeech_Egg() {
        state.stage = .egg
        // Even with forced roll, eggs don't speak
        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)
        XCTAssertNil(speech)
    }

    func testSpontaneousSpeech_Sleeping() {
        state.stage = .baby
        state.isSleeping = true
        // Even with forced roll, sleeping creatures don't speak
        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)
        XCTAssertNil(speech)
    }

    func testSpontaneousSpeech_NoTrigger() {
        state.stage = .baby
        // Roll above 0.3 should return nil
        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.5)
        XCTAssertNil(speech)
    }

    func testSpontaneousSpeech_Baby_Hungry() {
        state.stage = .baby
        state.hunger = 0 // Very hungry
        state.happiness = 50

        // Force speech with roll 0.0
        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)

        XCTAssertNotNil(speech)
        if let speech = speech {
            XCTAssertTrue(speech.contains("Hungwy") || speech.contains("Food"), "Speech was: \(speech)")
        }
    }

    func testSpontaneousSpeech_Baby_Sad() {
        state.stage = .baby
        state.hunger = 50
        state.happiness = 0 // Very sad

        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)

        XCTAssertNotNil(speech)
        if let speech = speech {
            XCTAssertTrue(speech.contains("Wuv") || speech.contains("Mama") || speech.contains("Peep"), "Speech was: \(speech)")
        }
    }

    func testSpontaneousSpeech_Baby_Happy() {
        state.stage = .baby
        state.hunger = 50
        state.happiness = 100 // Very happy

        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)

        XCTAssertNotNil(speech)
        if let speech = speech {
            XCTAssertTrue(speech.contains("Yay") || speech.contains("Hehe") || speech.contains("Wuv"), "Speech was: \(speech)")
        }
    }

    func testSpontaneousSpeech_Child_Hungry() {
        state.stage = .child
        state.hunger = 0 // Very hungry
        state.happiness = 50

        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)

        XCTAssertNotNil(speech)
        if let speech = speech {
            XCTAssertTrue(speech.contains("hungry") || speech.contains("tummy") || speech.contains("food"), "Speech was: \(speech)")
        }
    }

    func testSpontaneousSpeech_Child_Sad() {
        state.stage = .child
        state.hunger = 50
        state.happiness = 0 // Very sad

        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)

        XCTAssertNotNil(speech)
        if let speech = speech {
            XCTAssertTrue(speech.contains("Play") || speech.contains("bored") || speech.contains("play"), "Speech was: \(speech)")
        }
    }

    func testSpontaneousSpeech_Child_Happy() {
        state.stage = .child
        state.hunger = 50
        state.happiness = 100 // Very happy

        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)

        XCTAssertNotNil(speech)
        if let speech = speech {
            XCTAssertTrue(speech.contains("fun") || speech.contains("love") || speech.contains("Yay") || speech.contains("do"), "Speech was: \(speech)")
        }
    }

    func testSpontaneousSpeech_Teen_Bored() {
        state.stage = .teen
        state.hunger = 100 // Not hungry
        state.happiness = 0 // Very bored/unhappy

        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)

        XCTAssertNotNil(speech)
        if let speech = speech {
            XCTAssertTrue(speech.contains("boring") || speech.contains("Whatever") || speech.contains("fun"), "Speech was: \(speech)")
        }
    }

    func testSpontaneousSpeech_Adult_Named() {
        state.stage = .adult
        state.hunger = 100
        state.happiness = 50
        creatureAI.memoryManager.setOwnerName("Jules")

        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)
        XCTAssertNotNil(speech)
        if let speech = speech {
            XCTAssertFalse(speech.contains("%@"), "Should have replaced placeholder in: \(speech)")
        }
    }

    func testSpontaneousSpeech_Adult_NameReplacement_Explicit() {
        state.stage = .adult
        state.hunger = 100
        state.happiness = 50
        creatureAI.memoryManager.setOwnerName("Jules")

        // We want to verify that the name "Jules" appears if the template had a placeholder.
        // Since we can't force the template, we just check that no placeholders remain.
        // And if we get lucky with a greeting, it should have the name.

        let speech = creatureAI.spontaneousSpeech(for: state, randomRoll: 0.0)
        XCTAssertNotNil(speech)
        if let speech = speech {
             XCTAssertFalse(speech.contains("%@"), "Should not contain placeholder")
             if speech.lowercased().contains("hey ") {
                 XCTAssertTrue(speech.contains("Jules"), "Greeting should contain name")
             }
        }
    }
}

// Helper extension for Mock
extension MockLLMService {
    func setResponse(_ response: String) {
        self.responseToReturn = response
    }

    func setShouldFail(_ fail: Bool) {
        self.shouldFail = fail
    }

    func setAvailability(_ available: Bool) {
        self.shouldBeAvailable = available
    }
}
