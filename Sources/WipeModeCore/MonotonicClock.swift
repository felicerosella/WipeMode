// SPDX-License-Identifier: Apache-2.0

import Foundation

/// Seconds on a timeline that never jumps when the wall clock is changed or resynchronised,
/// and keeps advancing while the Mac sleeps. Session and chord timing must use it instead of
/// `Date`: a backwards wall-clock step would otherwise extend a session past its cap and
/// stall the exit chord.
public enum MonotonicClock {
    public static func now() -> TimeInterval {
        TimeInterval(clock_gettime_nsec_np(CLOCK_MONOTONIC)) / 1_000_000_000
    }
}
