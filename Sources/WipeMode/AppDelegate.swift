// SPDX-License-Identifier: Apache-2.0

import AppKit
import Carbon.HIToolbox
import ServiceManagement
import WipeModeCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let durationKey = "sessionDurationSeconds"
    private static let styleKey = "shieldStyle"

    private var statusItem: NSStatusItem!
    private var hotKey: HotKey?
    private var session: CleaningSession?
    private var durationItems: [NSMenuItem] = []
    private var styleItems: [NSMenuItem] = []
    private var loginItem: NSMenuItem!

    private var duration: Int {
        get { SessionClock.sanitized(duration: UserDefaults.standard.integer(forKey: Self.durationKey)) }
        set { UserDefaults.standard.set(newValue, forKey: Self.durationKey) }
    }

    private var style: ShieldStyle {
        get { ShieldStyle(storedValue: UserDefaults.standard.string(forKey: Self.styleKey)) }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: Self.styleKey) }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.isAutomaticCustomizeTouchBarMenuItemEnabled = false
        setUpStatusItem()
        hotKey = HotKey(
            keyCode: UInt32(kVK_ANSI_K),
            modifiers: UInt32(cmdKey | optionKey | controlKey),
            action: { [weak self] in self?.startSession() }
        )
        if hotKey == nil {
            NSLog("WipeMode: global shortcut could not be registered; use the menu bar icon")
        }
        if CommandLine.arguments.contains("--start") {
            startSession()
        }
    }

    private func setUpStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let image = NSImage(systemSymbolName: "sparkles", accessibilityDescription: "WipeMode")
        image?.isTemplate = true
        statusItem.button?.image = image

        let menu = NSMenu()
        let start = NSMenuItem(title: "Start Cleaning Mode", action: #selector(startFromMenu), keyEquivalent: "k")
        start.keyEquivalentModifierMask = [.command, .option, .control]
        start.target = self
        menu.addItem(start)
        menu.addItem(.separator())

        durationItems = SessionClock.allowedDurations.map { seconds in
            let title = seconds < 60 ? "\(seconds) seconds" : "\(seconds / 60) minute\(seconds == 60 ? "" : "s")"
            let item = NSMenuItem(title: title, action: #selector(selectDuration(_:)), keyEquivalent: "")
            item.tag = seconds
            item.target = self
            return item
        }
        menu.addItem(submenu(title: "Duration", items: durationItems))

        styleItems = ShieldStyle.allCases.enumerated().map { index, style in
            let item = NSMenuItem(title: style.title, action: #selector(selectStyle(_:)), keyEquivalent: "")
            item.tag = index
            item.target = self
            return item
        }
        menu.addItem(submenu(title: "Screen", items: styleItems))

        menu.addItem(.separator())
        loginItem = NSMenuItem(title: "Open at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        loginItem.target = self
        menu.addItem(loginItem)
        menu.addItem(.separator())
        menu.addItem(
            NSMenuItem(title: "Quit WipeMode", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
        refreshChecks()
    }

    private func submenu(title: String, items: [NSMenuItem]) -> NSMenuItem {
        let sub = NSMenu()
        items.forEach(sub.addItem)
        let parent = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        parent.submenu = sub
        return parent
    }

    private func refreshChecks() {
        let currentDuration = duration
        for item in durationItems { item.state = item.tag == currentDuration ? .on : .off }
        let currentStyle = style
        for item in styleItems { item.state = ShieldStyle.allCases[item.tag] == currentStyle ? .on : .off }
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
    }

    @objc private func selectDuration(_ sender: NSMenuItem) {
        duration = sender.tag
        refreshChecks()
    }

    @objc private func selectStyle(_ sender: NSMenuItem) {
        style = ShieldStyle.allCases[sender.tag]
        refreshChecks()
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
            }
        } catch {
            NSLog("WipeMode: could not change login item: %@", error.localizedDescription)
            let alert = NSAlert()
            alert.messageText = "Could not change Open at Login"
            alert.informativeText = error.localizedDescription
            NSApplication.shared.activate(ignoringOtherApps: true)
            alert.runModal()
        }
        refreshChecks()
    }

    @objc private func startFromMenu() {
        // Let the menu finish closing before taking over the screen.
        DispatchQueue.main.async { [weak self] in self?.startSession() }
    }

    private func startSession() {
        guard session == nil else { return }
        let newSession = CleaningSession(duration: TimeInterval(duration), style: style) { [weak self] in
            self?.session = nil
        }
        session = newSession
        newSession.begin()
    }
}
