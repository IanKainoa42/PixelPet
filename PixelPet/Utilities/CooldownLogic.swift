import Foundation

/// Logic for calculating cooldown progress and state
enum CooldownLogic {
    /// Calculates the progress of a cooldown from 1.0 (start) to 0.0 (end)
    /// - Parameters:
    ///   - end: The date when the cooldown ends
    ///   - duration: The total duration of the cooldown
    ///   - now: The current date
    /// - Returns: A value between 0.0 and 1.0
    static func progress(end: Date, duration: TimeInterval, now: Date = Date()) -> Double {
        let remaining = end.timeIntervalSince(now)

        // If cooldown has passed, progress is 0
        if remaining <= 0 {
            return 0
        }

        // If remaining is greater than duration (future cooldown?), cap at 1
        if remaining > duration {
            return 1
        }

        return remaining / duration
    }

    /// Checks if a cooldown is currently active
    /// - Parameters:
    ///   - end: The date when the cooldown ends
    ///   - now: The current date
    /// - Returns: True if the cooldown is active (now < end)
    static func isActive(end: Date, now: Date = Date()) -> Bool {
        now < end
    }
}
