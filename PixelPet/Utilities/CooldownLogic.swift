import Foundation

enum CooldownLogic {
    /// Calculates the current progress of a cooldown (from 1.0 down to 0.0)
    /// - Parameters:
    ///   - now: The current date
    ///   - end: The date when the cooldown ends
    ///   - duration: The total duration of the cooldown
    /// - Returns: A value between 0.0 and 1.0, where 1.0 represents the start of the cooldown
    ///            and 0.0 represents the end. Returns 0.0 if the cooldown has finished.
    static func progress(now: Date, end: Date, duration: TimeInterval) -> Double {
        let remaining = end.timeIntervalSince(now)
        guard remaining > 0, duration > 0 else { return 0.0 }
        return min(1.0, remaining / duration)
    }

    /// Determines if a cooldown is active
    /// - Parameters:
    ///   - now: The current date
    ///   - end: The date when the cooldown ends
    /// - Returns: True if the current date is before the end date.
    static func isActive(now: Date, end: Date) -> Bool {
        return now < end
    }
}
