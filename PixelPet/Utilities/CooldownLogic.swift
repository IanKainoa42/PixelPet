import Foundation

/// Centralized logic for calculating cooldown progress and active state.
enum CooldownLogic {
    /// Calculates the progress of a cooldown from 0.0 (started) to 1.0 (finished/ready).
    /// - Parameters:
    ///   - end: The date when the cooldown ends.
    ///   - duration: The total duration of the cooldown.
    ///   - now: The current date (defaults to Date()).
    /// - Returns: A value between 0.0 and 1.0 representing progress. 1.0 means fully cooled down.
    ///            Wait, CooldownOverlayView uses 1.0 as full cooldown and 0.0 as ready?
    ///            In CooldownOverlayView: `progress = min(1, remaining / duration)`.
    ///            Remaining is `end - now`.
    ///            If `remaining` is `duration`, progress is 1.
    ///            If `remaining` is 0, progress is 0.
    ///            So 1.0 means "just started" (full remaining time) and 0.0 means "ready".
    ///            I'll stick to this convention to match existing View logic.
    static func progress(end: Date, duration: TimeInterval, now: Date = Date()) -> Double {
        let remaining = end.timeIntervalSince(now)
        if remaining <= 0 { return 0 }
        if duration <= 0 { return 0 } // Avoid division by zero, treat as ready
        return min(1, remaining / duration)
    }

    /// Checks if a cooldown is currently active (i.e., time remains).
    /// - Parameters:
    ///   - end: The date when the cooldown ends.
    ///   - now: The current date (defaults to Date()).
    /// - Returns: True if the cooldown is still active.
    static func isActive(end: Date, now: Date = Date()) -> Bool {
        return end.timeIntervalSince(now) > 0
    }
}
