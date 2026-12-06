// SPDX-License-Identifier: Apache-2.0

import AppKit
import WipeModeCore

final class ShieldWindow: NSWindow {
    struct State {
        var remaining: String
        var exitProgress: Double
        var extendProgress: Double
        var isWarning: Bool
        var canExtend: Bool
    }

    private let style: ShieldStyle
    private let titleLabel = NSTextField(labelWithString: "Cleaning Mode")
    private let timeLabel = NSTextField(labelWithString: "")
    private let hintLabel = NSTextField(labelWithString: "")
    private let exitBar = NSProgressIndicator()
    private let extendBar = NSProgressIndicator()

    init(screen: NSScreen, style: ShieldStyle) {
        self.style = style
        super.init(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        level = NSWindow.Level(rawValue: Int(CGShieldingWindowLevel()))
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        backgroundColor = NSColor(white: style.backgroundWhite, alpha: 1)
        isOpaque = true
        hasShadow = false
        isReleasedWhenClosed = false
        setFrame(screen.frame, display: true)
        buildContent()
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    /// An empty bar replaces the app area of the Touch Bar so its keys do nothing.
    /// The system Control Strip (brightness, volume) stays under macOS control.
    override func makeTouchBar() -> NSTouchBar? {
        let bar = NSTouchBar()
        bar.defaultItemIdentifiers = [.flexibleSpace]
        return bar
    }

    func update(_ state: State) {
        timeLabel.stringValue = state.remaining
        timeLabel.textColor = state.isWarning ? .systemOrange : NSColor(white: style.foregroundWhite, alpha: 1)
        hintLabel.stringValue = Self.hint(canExtend: state.canExtend)
        exitBar.doubleValue = state.exitProgress
        exitBar.isHidden = state.exitProgress == 0
        extendBar.doubleValue = state.extendProgress
        extendBar.isHidden = state.extendProgress == 0
    }

    private static func hint(canExtend: Bool) -> String {
        var lines = ["Keyboard and trackpad are disabled.", "Hold both ⌘ keys for 3 seconds to exit."]
        if canExtend { lines.append("Hold both ⌥ keys for 1 second to add 30 seconds.") }
        return lines.joined(separator: "\n")
    }

    private func buildContent() {
        let primary = NSColor(white: style.foregroundWhite, alpha: 1)
        titleLabel.font = .systemFont(ofSize: 28, weight: .semibold)
        titleLabel.textColor = primary
        timeLabel.font = .monospacedDigitSystemFont(ofSize: 96, weight: .light)
        timeLabel.textColor = primary
        hintLabel.font = .systemFont(ofSize: 17)
        hintLabel.textColor = NSColor(white: style.secondaryWhite, alpha: 1)
        hintLabel.alignment = .center
        hintLabel.stringValue = Self.hint(canExtend: true)
        for bar in [exitBar, extendBar] {
            bar.style = .bar
            bar.isIndeterminate = false
            bar.minValue = 0
            bar.maxValue = 1
            bar.isHidden = true
            bar.widthAnchor.constraint(equalToConstant: 240).isActive = true
        }

        let stack = NSStackView(views: [titleLabel, timeLabel, hintLabel, exitBar, extendBar])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false

        let root = NSView()
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: root.centerYAnchor),
        ])
        contentView = root
    }
}
