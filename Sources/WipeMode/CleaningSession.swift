// SPDX-License-Identifier: Apache-2.0

import AppKit
import WipeModeCore

/// Covers every screen and swallows keyboard, mouse and trackpad input until the
/// timer runs out or both Command keys are held. Uses only sandbox-safe APIs:
/// kiosk presentation options plus a local event monitor, no event tap.
final class CleaningSession {
    private static let exitHoldSeconds: TimeInterval = 3
    private static let extendHoldSeconds: TimeInterval = 1
    private static let swallowedEvents: NSEvent.EventTypeMask = [
        .keyDown, .keyUp, .flagsChanged,
        .leftMouseDown, .leftMouseUp, .leftMouseDragged,
        .rightMouseDown, .rightMouseUp, .rightMouseDragged,
        .otherMouseDown, .otherMouseUp, .otherMouseDragged,
        .scrollWheel, .magnify, .rotate, .swipe, .smartMagnify, .pressure,
        .directTouch,
    ]

    private var clock: SessionClock
    private var exitChord = ModifierChord.bothCommands(holdDuration: CleaningSession.exitHoldSeconds)
    private var extendChord = ModifierChord.bothOptions(holdDuration: CleaningSession.extendHoldSeconds)
    private let style: ShieldStyle
    private let onEnd: () -> Void

    private var windows: [ShieldWindow] = []
    private var monitor: Any?
    private var ticker: Timer?
    private var savedPresentationOptions: NSApplication.PresentationOptions = []
    private var warned = false
    private var ended = false

    init(duration: TimeInterval, style: ShieldStyle, onEnd: @escaping () -> Void) {
        self.clock = SessionClock(start: MonotonicClock.now(), duration: duration)
        self.style = style
        self.onEnd = onEnd
    }

    func begin() {
        let app = NSApplication.shared
        savedPresentationOptions = app.presentationOptions
        app.activate(ignoringOtherApps: true)
        app.presentationOptions = [
            .hideDock, .hideMenuBar,
            .disableProcessSwitching, .disableForceQuit,
            .disableSessionTermination, .disableHideApplication,
            .disableAppleMenu,
        ]

        windows = NSScreen.screens.map { ShieldWindow(screen: $0, style: style) }
        for window in windows { window.orderFrontRegardless() }
        windows.first?.makeKeyAndOrderFront(nil)
        NSCursor.hide()

        monitor = NSEvent.addLocalMonitorForEvents(matching: Self.swallowedEvents) { [weak self] event in
            if event.type == .flagsChanged, let self {
                let now = MonotonicClock.now()
                self.exitChord.update(rawModifierFlags: event.modifierFlags.rawValue, now: now)
                self.extendChord.update(rawModifierFlags: event.modifierFlags.rawValue, now: now)
            }
            return nil
        }

        ticker = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in self?.tick() }
        tick()
    }

    private func tick() {
        let now = MonotonicClock.now()
        if extendChord.consumeIfSatisfied(now: now), clock.extend() {
            warned = false
        }
        if clock.isExpired(now: now) || exitChord.isSatisfied(now: now) {
            end()
            return
        }

        let warning = clock.isInWarning(now: now)
        if warning && !warned {
            warned = true
            NSSound.beep()
        }

        let state = ShieldWindow.State(
            remaining: SessionClock.format(seconds: clock.remainingSeconds(now: now)),
            exitProgress: exitChord.progress(now: now),
            extendProgress: extendChord.progress(now: now),
            isWarning: warning,
            canExtend: clock.duration < SessionClock.maximumTotal
        )
        for window in windows { window.update(state) }
        // Another app (e.g. a notification click) must not keep focus mid-session.
        if !NSApplication.shared.isActive { NSApplication.shared.activate(ignoringOtherApps: true) }
    }

    private func end() {
        guard !ended else { return }
        ended = true
        ticker?.invalidate()
        if let monitor { NSEvent.removeMonitor(monitor) }
        for window in windows { window.orderOut(nil) }
        windows.removeAll()
        NSCursor.unhide()
        NSApplication.shared.presentationOptions = savedPresentationOptions
        onEnd()
    }
}
