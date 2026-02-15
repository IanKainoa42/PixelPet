import Foundation

/// Filters LLM output to match the creature's vocabulary level
enum VocabularyFilter {
    
    // Baby vocabulary - only these words/sounds allowed
    static let babyWords: Set<String> = [
        "peep", "mama", "dada", "dad", "mom",
        "hungwy", "hungry", "sleepy", "sleep",
        "yay", "no", "yes", "wuv", "love",
        "hehe", "oooh", "ooh", "ahh",
        "want", "food", "play", "hi", "bye",
        "me", "my", "you", "i"
    ]
    
    // Simple words for child vocabulary (common 500 words)
    static let childComplexWords: Set<String> = [
        "therefore", "however", "consequently", "furthermore",
        "nevertheless", "accordingly", "subsequently", "particularly",
        "specifically", "essentially", "fundamentally", "primarily",
        "ultimately", "approximately", "significantly", "relatively"
    ]

    // Child vocabulary replacements
    private static let childReplacements: [String: String] = [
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

    // Baby speak transformations
    private static let babifications: [String: String] = [
        "love": "wuv",
        "hungry": "hungwy",
        "little": "wittle",
        "please": "pwease",
        "sorry": "sowwy",
        "really": "weally",
        "water": "wa-wa"
    ]
    
    private static let replacements: [String: String] = [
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

    private static let babifications: [String: String] = [
        "love": "wuv",
        "hungry": "hungwy",
        "little": "wittle",
        "please": "pwease",
        "sorry": "sowwy",
        "really": "weally",
        "water": "wa-wa"
    ]

    /// Filter the response based on evolution stage
    static func filter(_ text: String, for stage: EvolutionStage) -> String {
        switch stage {
        case .egg:
            return "" // Eggs don't talk
            
        case .baby:
            return filterToBabySpeak(text)
            
        case .child:
            return simplifyForChild(text)
            
        default:
            // Teens and adults speak freely
            return text
        }
    }
    
    // MARK: - Baby Filter
    
    private static func filterToBabySpeak(_ text: String) -> String {
        let lowerText = text.lowercased()

        // If the response is already short and simple, just clean it up
        let words = lowerText
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
        
        // Extract only allowed words
        var allowedWords: [String] = []
        for word in words {
            let cleaned = word.trimmingCharacters(in: .punctuationCharacters)
            if babyWords.contains(cleaned) {
                allowedWords.append(word)
            }
        }
        
        // If we got some words, use them
        if !allowedWords.isEmpty {
            let result = allowedWords.prefix(3).joined(separator: " ")
            return result.isEmpty ? "Peep! 🐣" : result + " 🐣"
        }
        
        // Fallback to context-appropriate baby speak
        if lowerText.contains("food") || lowerText.contains("eat") || lowerText.contains("hungry") {
            return "Hungwy! 😫"
        } else if lowerText.contains("play") || lowerText.contains("fun") {
            return "Yay yay! 🎉"
        } else if lowerText.contains("love") || lowerText.contains("like") {
            return "Wuv! 💕"
        } else if lowerText.contains("sleep") || lowerText.contains("tired") {
            return "Sleepy... 💤"
        } else if lowerText.contains("no") || lowerText.contains("don't") {
            return "No no! 😤"
        } else if lowerText.contains("yes") || lowerText.contains("happy") {
            return "Yay! ✨"
        }
        
        return "Peep peep! 🐣"
    }
    
    // MARK: - Child Filter
    
    // Replace complex words with simpler alternatives
    private static let childReplacements: [String: String] = [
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

    private static func simplifyForChild(_ text: String) -> String {
        var result = text
        
        // Replace complex words with simpler alternatives
        for (complex, simple) in replacements {
            result = result.replacingOccurrences(
                of: complex,
                with: simple,
                options: .caseInsensitive
            )
        }
        
        // Remove overly complex words entirely
        for word in childComplexWords {
            result = result.replacingOccurrences(
                of: word,
                with: "",
                options: .caseInsensitive
            )
        }
        
        // Clean up extra spaces
        result = result.components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        
        // Limit length for child
        var sentences: [String] = []
        result.enumerateSubstrings(in: result.startIndex..., options: .bySentences) { (substring, _, _, _) in
            if let sentence = substring {
                sentences.append(sentence.trimmingCharacters(in: .whitespacesAndNewlines))
            }
        }

        if sentences.count > 2 {
            result = sentences.prefix(2).joined(separator: " ")
            if !result.hasSuffix(".") && !result.hasSuffix("!") && !result.hasSuffix("?") {
                result += "!"
            }
        }
        
        return result
    }
    
    // MARK: - Helpers
    
    private static let babyReplacements: [String: String] = [
        "love": "wuv",
        "hungry": "hungwy",
        "little": "wittle",
        "please": "pwease",
        "sorry": "sowwy",
        "really": "weally",
        "water": "wa-wa"
    ]

    /// Add cute baby-speak transformations
    static func babify(_ text: String) -> String {
        var result = text.lowercased()
        
        for (original, baby) in babifications {
            result = result.replacingOccurrences(of: original, with: baby)
        }
        
        return result
    }
}
