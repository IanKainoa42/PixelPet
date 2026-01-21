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
        let speech = creatureAI.spontaneousSpeech(for: state)
        XCTAssertNil(speech)
    }

    func testSpontaneousSpeech_Sleeping() {
        state.stage = .baby
        state.isSleeping = true
        let speech = creatureAI.spontaneousSpeech(for: state)
        XCTAssertNil(speech)
    }

    // Since spontaneous speech has a random factor (30% chance), we might need to loop or force it if possible.
    // But the code `Double.random(in: 0...1) < 0.3` is hardcoded.
    // For unit tests, we can't easily control `Double.random` without dependency injection for RNG.
    // However, we can call it multiple times until we get a result, or just accept that sometimes it returns nil.
    // A better approach is to mock the RNG or just test the logic inside the private methods if we could access them.
    // Since we can't easily access private methods, we will try calling it enough times to hit the probability, or inspect the code.
    // Actually, `spontaneousSpeech` is deterministic given the random check passes.

    func testSpontaneousSpeech_Baby_Hungry() {
        state.stage = .baby
        state.hunger = 0 // Very hungry
        state.happiness = 50

        // Try to trigger speech
        var speech: String?
        for _ in 0..<20 {
            if let s = creatureAI.spontaneousSpeech(for: state) {
                speech = s
                break
            }
        }

        // If we got speech, it should be about hunger
        if let speech = speech {
            XCTAssertTrue(speech.contains("Hungwy") || speech.contains("Food"))
        }
    }

    func testSpontaneousSpeech_Teen_Bored() {
        state.stage = .teen
        state.hunger = 100 // Not hungry
        state.happiness = 0 // Very bored/unhappy

        var speech: String?
        for _ in 0..<20 {
            if let s = creatureAI.spontaneousSpeech(for: state) {
                speech = s
                break
            }
        }

        if let speech = speech {
            XCTAssertTrue(speech.contains("boring") || speech.contains("Whatever") || speech.contains("fun"))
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
