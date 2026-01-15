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
    func spontaneousSpeech(for state: GameState) -> String? {
        let stage = state.stage
        
        // Eggs don't talk
        guard stage != .egg else { return nil }
        
        // Don't speak while sleeping
        guard !state.isSleeping else { return nil }
        
        // Random chance to speak
        guard Double.random(in: 0...1) < 0.3 else { return nil }
        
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
            return ["Hungwy! 😫", "Food? 🥺", "Hungwy hungwy! 😭"].randomElement()!
        } else if state.happiness < 30 {
            return ["Wuv? 🥺", "Mama? 😢", "Peep... 😔"].randomElement()!
        } else if state.happiness > 70 {
            return ["Yay! ✨", "Hehe! 🐣", "Wuv! 💕"].randomElement()!
        }
        return ["Peep! 🐣", "Oooh! 👀", "Hehe! 😊"].randomElement()!
    }
    
    private func childSpontaneousSpeech(state: GameState) -> String {
        if state.hunger < 30 {
            return ["I'm hungry! Can I have food? 🥺", "My tummy is rumbly! 😫", "Food please? 🍔"].randomElement()!
        } else if state.happiness < 30 {
            return ["Play with me? 🥺", "I'm bored... 😔", "Why no play? 😢"].randomElement()!
        } else if state.happiness > 70 {
            return ["This is fun! 🎉", "I love you! 💕", "Yay yay yay! ✨", "What we do now? 🤔"].randomElement()!
        }
        return ["Hi hi! 👋", "What's that? 🤔", "Look look! 👀", "Ooh pretty! ✨"].randomElement()!
    }
    
    private func teenSpontaneousSpeech(state: GameState) -> String {
        if state.hunger < 30 {
            return ["Ugh, I'm literally starving 🙄", "Can we like, get some food? 😤", "Sooo hungry right now..."].randomElement()!
        } else if state.happiness < 30 {
            return ["This is boring... 😒", "Whatever I guess 🙄", "Can we do something fun? 😔"].randomElement()!
        } else if state.happiness > 70 {
            return ["Today's actually pretty good! 😊", "You're like, the best 💕", "This is lowkey awesome ✨"].randomElement()!
        }
        return ["Sup 😎", "So anyway... 💭", "Hey! 👋", "What's going on? 🤔"].randomElement()!
    }
    
    private func adultSpontaneousSpeech(state: GameState) -> String {
        let name = memoryManager.memory.ownerName ?? "friend"
        
        if state.hunger < 30 {
            return ["Hey \(name), I could really use a snack! 🍔", "Getting a bit hungry over here!", "Food would be amazing right about now 😋"].randomElement()!
        } else if state.happiness < 30 {
            return ["I miss hanging out with you, \(name) 💙", "Could use some company!", "Feeling a bit lonely... 🥺"].randomElement()!
        } else if state.happiness > 70 {
            return ["Life is good! 😊", "Thanks for taking such good care of me, \(name)! 💕", "I'm so lucky to have you ✨", "What a great day! 🌟"].randomElement()!
        }
        return ["Hey \(name)! 👋", "What's on your mind? 💭", "Nice to see you! 😊", "How's it going? 🙂"].randomElement()!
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
}
