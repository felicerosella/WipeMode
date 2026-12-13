// SPDX-License-Identifier: Apache-2.0

import Foundation

public struct SessionClock {
    public static let allowedDurations: [Int] = [30, 60, 120, 300]
    public static let defaultDuration = 60
    public static let extensionStep: TimeInterval = 30
    /// Upper bound on a whole session, extensions included, so the Mac is never locked for long.
    public static let maximumTotal: TimeInterval = 600
    public static let warningThreshold = 5

    public let start: TimeInterval
    public private(set) var duration: TimeInterval

    public init(start: TimeInterval, duration: TimeInterval) {
        self.start = start
        self.duration = min(duration, Self.maximumTotal)
    }

    public func remainingSeconds(now: TimeInterval) -> Int {
        max(0, Int((duration - (now - start)).rounded(.up)))
    }

    public func isExpired(now: TimeInterval) -> Bool {
        (now - start) >= duration
    }

    public func isInWarning(now: TimeInterval) -> Bool {
        !isExpired(now: now) && remainingSeconds(now: now) <= Self.warningThreshold
    }

    /// Adds `extensionStep` seconds, capped at `maximumTotal`. Returns false when already at the cap.
    @discardableResult
    public mutating func extend() -> Bool {
        let extended = min(duration + Self.extensionStep, Self.maximumTotal)
        guard extended > duration else { return false }
        duration = extended
        return true
    }

    /// Clamps a stored preference to a supported value so a corrupted default cannot lock the user out for long.
    public static func sanitized(duration: Int) -> Int {
        allowedDurations.contains(duration) ? duration : defaultDuration
    }

    public static func format(seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
