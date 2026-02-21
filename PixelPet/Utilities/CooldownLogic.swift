import Foundation

/// Centralized logic for cooldown calculations to avoid view clutter and ensure consistency.
enum CooldownLogic {
    /// Calculate the progress of a cooldown (0.0 to 1.0)
    /// - Parameters:
    ///   - end: The date when the cooldown ends
    ///   - duration: The total duration of the cooldown
    ///   - now: The current date
    /// - Returns: A value between 0.0 (ready) and 1.0 (just started), or used for progress bar filling.
    ///   If remaining time is > 0, progress is remaining / duration.
    static func progress(end: Date, duration: TimeInterval, now: Date) -> Double {
        let remaining = end.timeIntervalSince(now)
        guard remaining > 0, duration > 0 else { return 0 }
        return min(1, remaining / duration)
    }

    /// Check if a cooldown is currently active
    /// - Parameters:
    ///   - end: The date when the cooldown ends
    ///   - now: The current date
    /// - Returns: True if the current date is before the end date
    static func isActive(end: Date, now: Date) -> Bool {
        return now < end
    }
}
