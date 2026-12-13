// SPDX-License-Identifier: Apache-2.0

import Foundation

/// Tracks a two-handed modifier chord (e.g. both Command keys) held for a given time.
/// Two-handed chords are unlikely to happen by accident while wiping the keyboard.
public struct ModifierChord {
    // Device-dependent modifier bits from IOLLEvent.h (NX_DEVICEL*/NX_DEVICER* masks).
    public static let leftCommandMask: UInt = 0x0000_0008
    public static let rightCommandMask: UInt = 0x0000_0010
    public static let leftOptionMask: UInt = 0x0000_0020
    public static let rightOptionMask: UInt = 0x0000_0040

    public static func bothCommands(holdDuration: TimeInterval) -> ModifierChord {
        ModifierChord(requiredMask: leftCommandMask | rightCommandMask, holdDuration: holdDuration)
    }

    public static func bothOptions(holdDuration: TimeInterval) -> ModifierChord {
        ModifierChord(requiredMask: leftOptionMask | rightOptionMask, holdDuration: holdDuration)
    }

    public let requiredMask: UInt
    public let holdDuration: TimeInterval
    private var heldSince: TimeInterval?
    private var consumed = false

    public init(requiredMask: UInt, holdDuration: TimeInterval) {
        self.requiredMask = requiredMask
        self.holdDuration = holdDuration
    }

    public mutating func update(rawModifierFlags flags: UInt, now: TimeInterval) {
        if flags & requiredMask == requiredMask {
            if heldSince == nil { heldSince = now }
        } else {
            heldSince = nil
            consumed = false
        }
    }

    public func progress(now: TimeInterval) -> Double {
        guard let heldSince, !consumed else { return 0 }
        guard holdDuration > 0 else { return 1 }
        return min(max((now - heldSince) / holdDuration, 0), 1)
    }

    public func isSatisfied(now: TimeInterval) -> Bool {
        heldSince != nil && !consumed && progress(now: now) >= 1
    }

    /// Returns true once per hold: the keys must be released before the chord fires again.
    public mutating func consumeIfSatisfied(now: TimeInterval) -> Bool {
        guard isSatisfied(now: now) else { return false }
        consumed = true
        return true
    }
}
