import Foundation

/// Main AI controller for the creature
@MainActor
class CreatureAI: ObservableObject {
    @Published var currentSpeech: String?
    @Published var isThinking: Bool = false
    @Published var isLLMAvailable: Bool = false
    
    private let llmService: LLMServiceProtocol
    let memoryManager = MemoryManager()
    
    init(llmService: LLMServiceProtocol = LLMService()) {
        self.llmService = llmService
        Task {
            await checkLLMAvailability()
        }
    }
    
    // MARK: - LLM Status
    
    func checkLLMAvailability() async {
        isLLMAvailable = await llmService.isAvailable()
    }
    
    // MARK: - Generate Response
    
    /// Generate a response to user input based on current stage
    func respond(to input: String, stage: EvolutionStage, state: GameState) async -> String {
        // Eggs don't talk
        guard stage != .egg else {
            return ""
        }
        
        isThinking = true
        defer { isThinking = false }
        
        // Build stage-appropriate prompt
        let systemPrompt = StagePrompts.buildPrompt(
            for: stage,
            memory: memoryManager.memory,
            state: state
        )
        
        var response: String
        
        // Try LLM first
        if isLLMAvailable {
            do {
                response = try await llmService.generate(
                    system: systemPrompt,
                    user: input
                )
            } catch {
                print("LLM error: \(error)")
                response = generateFallbackResponse(for: stage, input: input, state: state)
            }
        } else {
            response = generateFallbackResponse(for: stage, input: input, state: state)
        }
        
        // Filter vocabulary for younger stages
        response = VocabularyFilter.filter(response, for: stage)
        
        // Record the conversation
        memoryManager.recordConversation(user: input, creature: response)
        
        // Update current speech
        currentSpeech = response
        
        return response
    }
    
    // MARK: - Spontaneous Speech
    
    /// Generate spontaneous speech based on current state (when bored, hungry, etc.)
    /// - Parameters:
    ///   - state: The current game state
    ///   - randomRoll: Optional deterministic value 0-1 for testing. If nil, uses random.
    func spontaneousSpeech(for state: GameState, randomRoll: Double? = nil) -> String? {
        let stage = state.stage
        
        // Eggs don't talk
        guard stage != .egg else { return nil }
        
        // Don't speak while sleeping
        guard !state.isSleeping else { return nil }
        
        // Random chance to speak (30% chance)
        let roll = randomRoll ?? Double.random(in: 0...1)
        guard roll < 0.3 else { return nil }
        
        let response: String
        
        switch stage {
        case .baby:
            response = babySpontaneousSpeech(state: state)
        case .child:
            response = childSpontaneousSpeech(state: state)
        case .teen:
            response = teenSpontaneousSpeech(state: state)
        default:
            response = adultSpontaneousSpeech(state: state)
        }
        
        currentSpeech = response
        return response
    }
    
    private func babySpontaneousSpeech(state: GameState) -> String {
        if state.hunger < 30 {
            return Phrases.Baby.hungry.randomElement()!
        } else if state.happiness < 30 {
            return Phrases.Baby.sad.randomElement()!
        } else if state.happiness > 70 {
            return Phrases.Baby.happy.randomElement()!
        }
        return Phrases.Baby.neutral.randomElement()!
    }
    
    private func childSpontaneousSpeech(state: GameState) -> String {
        if state.hunger < 30 {
            return Phrases.Child.hungry.randomElement()!
        } else if state.happiness < 30 {
            return Phrases.Child.sad.randomElement()!
        } else if state.happiness > 70 {
            return Phrases.Child.happy.randomElement()!
        }
        return Phrases.Child.neutral.randomElement()!
    }
    
    private func teenSpontaneousSpeech(state: GameState) -> String {
        if state.hunger < 30 {
            return Phrases.Teen.hungry.randomElement()!
        } else if state.happiness < 30 {
            return Phrases.Teen.sad.randomElement()!
        } else if state.happiness > 70 {
            return Phrases.Teen.happy.randomElement()!
        }
        return Phrases.Teen.neutral.randomElement()!
    }
    
    private func adultSpontaneousSpeech(state: GameState) -> String {
        let name = memoryManager.memory.ownerName ?? "friend"
        
        let phraseGenerator: (String) -> String
        if state.hunger < 30 {
            phraseGenerator = Phrases.Adult.hungry.randomElement()!
        } else if state.happiness < 30 {
            phraseGenerator = Phrases.Adult.sad.randomElement()!
        } else if state.happiness > 70 {
            phraseGenerator = Phrases.Adult.happy.randomElement()!
        } else {
            phraseGenerator = Phrases.Adult.neutral.randomElement()!
        }

        return phraseGenerator(name)
    }
    
    // MARK: - Fallback Responses
    
    private func generateFallbackResponse(for stage: EvolutionStage, input: String, state: GameState) -> String {
        let lower = input.lowercased()
        
        switch stage {
        case .baby:
            return babySpontaneousSpeech(state: state)
            
        case .child:
            if lower.contains("name") {
                return "Name? What's a name? Do I have one? 🤔"
            } else if lower.contains("play") {
                return "Yay! Play! I wanna play! 🎉"
            } else if lower.contains("love") || lower.contains("like") {
                return "Aww! I wuv you too! 💕"
            }
            return "Ooh! Tell me more! What's that mean? 🤔"
            
        case .teen:
            if lower.contains("name") {
                return "Yeah, I know my name. It's like, whatever 😎"
            } else if lower.contains("play") || lower.contains("game") {
                return "Ooh games? Now we're talking! 🎮"
            } else if lower.contains("love") {
                return "Aww, that's actually really sweet 💕"
            }
            return "Oh cool, tell me more! 🤔"
            
        default:
            let name = memoryManager.memory.ownerName ?? "friend"
            if lower.contains("name") {
                if let creatureName = memoryManager.memory.creatureName {
                    return "Yes! I'm \(creatureName)! Nice to meet you properly, \(name)! 😊"
                }
                return "I don't have a name yet... would you like to give me one? 🥺"
            } else if lower.contains("play") || lower.contains("game") {
                return "I'd love to play! What should we do? 🎮"
            } else if lower.contains("love") {
                return "I love you too, \(name)! You mean everything to me 💕"
            }
            return "That's interesting, \(name)! Tell me more about it 😊"
        }
    }
    
    // MARK: - Clear Speech
    
    func clearSpeech() {
        currentSpeech = nil
    }

    // MARK: - Constants

    private struct Phrases {
        struct Baby {
            static let hungry = ["Hungwy! 😫", "Food? 🥺", "Hungwy hungwy! 😭"]
            static let sad = ["Wuv? 🥺", "Mama? 😢", "Peep... 😔"]
            static let happy = ["Yay! ✨", "Hehe! 🐣", "Wuv! 💕"]
            static let neutral = ["Peep! 🐣", "Oooh! 👀", "Hehe! 😊"]
        }

        struct Child {
            static let hungry = ["I'm hungry! Can I have food? 🥺", "My tummy is rumbly! 😫", "Food please? 🍔"]
            static let sad = ["Play with me? 🥺", "I'm bored... 😔", "Why no play? 😢"]
            static let happy = ["This is fun! 🎉", "I love you! 💕", "Yay yay yay! ✨", "What we do now? 🤔"]
            static let neutral = ["Hi hi! 👋", "What's that? 🤔", "Look look! 👀", "Ooh pretty! ✨"]
        }

        struct Teen {
            static let hungry = ["Ugh, I'm literally starving 🙄", "Can we like, get some food? 😤", "Sooo hungry right now..."]
            static let sad = ["This is boring... 😒", "Whatever I guess 🙄", "Can we do something fun? 😔"]
            static let happy = ["Today's actually pretty good! 😊", "You're like, the best 💕", "This is lowkey awesome ✨"]
            static let neutral = ["Sup 😎", "So anyway... 💭", "Hey! 👋", "What's going on? 🤔"]
        }

        struct Adult {
            static let hungry: [(String) -> String] = [
                { "Hey \($0), I could really use a snack! 🍔" },
                { _ in "Getting a bit hungry over here!" },
                { _ in "Food would be amazing right about now 😋" }
            ]
            static let sad: [(String) -> String] = [
                { "I miss hanging out with you, \($0) 💙" },
                { _ in "Could use some company!" },
                { _ in "Feeling a bit lonely... 🥺" }
            ]
            static let happy: [(String) -> String] = [
                { _ in "Life is good! 😊" },
                { "Thanks for taking such good care of me, \($0)! 💕" },
                { _ in "I'm so lucky to have you ✨" },
                { _ in "What a great day! 🌟" }
            ]
            static let neutral: [(String) -> String] = [
                { "Hey \($0)! 👋" },
                { _ in "What's on your mind? 💭" },
                { _ in "Nice to see you! 😊" },
                { _ in "How's it going? 🙂" }
            ]
        }
    }
}
