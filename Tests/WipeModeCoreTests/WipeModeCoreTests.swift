// SPDX-License-Identifier: Apache-2.0

import Foundation
import Testing

@testable import WipeModeCore

private let t0: TimeInterval = 1_000
private let bothCmd = ModifierChord.leftCommandMask | ModifierChord.rightCommandMask
private let bothOpt = ModifierChord.leftOptionMask | ModifierChord.rightOptionMask

@Test func chordRequiresBothKeys() {
    var chord = ModifierChord.bothCommands(holdDuration: 3)
    chord.update(rawModifierFlags: ModifierChord.leftCommandMask, now: t0)
    #expect(!chord.isSatisfied(now: t0 + 10))
    chord.update(rawModifierFlags: ModifierChord.rightCommandMask, now: t0)
    #expect(!chord.isSatisfied(now: t0 + 10))
}

@Test func chordSatisfiedAfterHoldDuration() {
    var chord = ModifierChord.bothCommands(holdDuration: 3)
    chord.update(rawModifierFlags: bothCmd, now: t0)
    #expect(!chord.isSatisfied(now: t0 + 2.9))
    #expect(chord.isSatisfied(now: t0 + 3))
    #expect(chord.progress(now: t0 + 1.5) == 0.5)
}

@Test func releasingResetsTheTimer() {
    var chord = ModifierChord.bothCommands(holdDuration: 3)
    chord.update(rawModifierFlags: bothCmd, now: t0)
    chord.update(rawModifierFlags: 0, now: t0 + 2)
    chord.update(rawModifierFlags: bothCmd, now: t0 + 2.5)
    #expect(!chord.isSatisfied(now: t0 + 4))
    #expect(chord.isSatisfied(now: t0 + 5.5))
}

@Test func extraModifiersDoNotRestartTheHold() {
    var chord = ModifierChord.bothCommands(holdDuration: 3)
    chord.update(rawModifierFlags: bothCmd, now: t0)
    chord.update(rawModifierFlags: bothCmd | 0x100, now: t0 + 2)
    #expect(chord.isSatisfied(now: t0 + 3))
}

@Test func commandChordIgnoresOptionKeys() {
    var chord = ModifierChord.bothCommands(holdDuration: 1)
    chord.update(rawModifierFlags: bothOpt, now: t0)
    #expect(!chord.isSatisfied(now: t0 + 5))
}

@Test func consumedChordFiresOncePerHold() {
    var chord = ModifierChord.bothOptions(holdDuration: 1)
    chord.update(rawModifierFlags: bothOpt, now: t0)
    let r1 = chord.consumeIfSatisfied(now: t0 + 1)
    #expect(r1)
    let r2 = chord.consumeIfSatisfied(now: t0 + 5)
    #expect(!r2)
    #expect(chord.progress(now: t0 + 5) == 0)
    chord.update(rawModifierFlags: 0, now: t0 + 6)
    chord.update(rawModifierFlags: bothOpt, now: t0 + 7)
    let r3 = chord.consumeIfSatisfied(now: t0 + 8)
    #expect(r3)
}

@Test func clockCountsDownAndExpires() {
    let clock = SessionClock(start: t0, duration: 60)
    #expect(clock.remainingSeconds(now: t0) == 60)
    #expect(clock.remainingSeconds(now: t0 + 0.2) == 60)
    #expect(clock.remainingSeconds(now: t0 + 59.5) == 1)
    #expect(!clock.isExpired(now: t0 + 59.9))
    #expect(clock.isExpired(now: t0 + 60))
    #expect(clock.remainingSeconds(now: t0 + 90) == 0)
}

@Test func warningCoversOnlyTheLastSeconds() {
    let clock = SessionClock(start: t0, duration: 30)
    #expect(!clock.isInWarning(now: t0 + 24))
    #expect(clock.isInWarning(now: t0 + 25.5))
    #expect(!clock.isInWarning(now: t0 + 30))
}

@Test func extendAddsStepUpToTheCap() {
    var clock = SessionClock(start: t0, duration: 60)
    let r4 = clock.extend()
    #expect(r4)
    #expect(clock.duration == 90)
    var long = SessionClock(start: t0, duration: 580)
    let r5 = long.extend()
    #expect(r5)
    #expect(long.duration == SessionClock.maximumTotal)
    let r6 = long.extend()
    #expect(!r6)
}

@Test func initialDurationIsCapped() {
    #expect(SessionClock(start: t0, duration: 10_000).duration == SessionClock.maximumTotal)
}

@Test func durationIsSanitized() {
    #expect(SessionClock.sanitized(duration: 120) == 120)
    #expect(SessionClock.sanitized(duration: 0) == SessionClock.defaultDuration)
    #expect(SessionClock.sanitized(duration: 86_400) == SessionClock.defaultDuration)
}

@Test func formatsMinutesAndSeconds() {
    #expect(SessionClock.format(seconds: 65) == "1:05")
    #expect(SessionClock.format(seconds: 9) == "0:09")
}

@Test func shieldStyleFallsBackToDefault() {
    #expect(ShieldStyle(storedValue: "white") == .white)
    #expect(ShieldStyle(storedValue: "purple") == .default)
    #expect(ShieldStyle(storedValue: nil) == .default)
}

@Test func monotonicClockAdvancesWithElapsedTime() async throws {
    let before = MonotonicClock.now()
    try await Task.sleep(nanoseconds: 50_000_000)
    let elapsed = MonotonicClock.now() - before
    #expect(elapsed >= 0.05)
    #expect(elapsed < 5)
}
