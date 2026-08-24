import Cocoa
import SwiftUI
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var toggleMenuItem: NSMenuItem!
    private var launchAtLoginItem: NSMenuItem!
    private var settingsWindow: NSWindow?
    private var cancellables: Set<AnyCancellable> = []

    private let appState = AppState.shared

    func applicationDidFinishLaunching(_ notification: Notification) {
        observeAppState()
        applyMenuBarVisibility(appState.showMenuBarIcon)
        appState.syncFromExternalChange()
        observeDarwinNotifications()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettingsWindow()
        return true
    }

    private func observeAppState() {
        appState.$showMenuBarIcon
            .removeDuplicates()
            .sink { [weak self] visible in
                self?.applyMenuBarVisibility(visible)
            }
            .store(in: &cancellables)

        appState.$isAwakeEnabled
            .sink { [weak self] active in
                self?.refreshMenuState(active: active)
            }
            .store(in: &cancellables)
    }

    private func applyMenuBarVisibility(_ visible: Bool) {
        if visible {
            guard statusItem == nil else { return }
            setupStatusItem()
        } else {
            guard let item = statusItem else { return }
            NSStatusBar.system.removeStatusItem(item)
            statusItem = nil
        }
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(
            systemSymbolName: "cup.and.saucer.fill",
            accessibilityDescription: "StayAwake"
        )

        let menu = NSMenu()

        toggleMenuItem = NSMenuItem(
            title: "Keep Mac Awake",
            action: #selector(toggleAwake),
            keyEquivalent: ""
        )
        toggleMenuItem.target = self
        menu.addItem(toggleMenuItem)

        menu.addItem(.separator())

        menu.addItem(NSMenuItem(
            title: "Settings…",
            action: #selector(showSettingsWindow),
            keyEquivalent: ","
        ))

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit StayAwake", action: #selector(quit), keyEquivalent: "q"))

        for menuItem in menu.items { menuItem.target = menuItem.target ?? self }
        item.menu = menu

        statusItem = item
        refreshMenuState(active: appState.isAwakeEnabled)
    }

    private func observeDarwinNotifications() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterAddObserver(
            center,
            observer,
            { _, observer, _, _, _ in
                guard let observer else { return }
                let me = Unmanaged<AppDelegate>.fromOpaque(observer).takeUnretainedValue()
                DispatchQueue.main.async {
                    me.appState.syncFromExternalChange()
                }
            },
            AwakeState.toggleNotificationName,
            nil,
            .deliverImmediately
        )
    }

    private func refreshMenuState(active: Bool) {
        guard let statusItem else { return }
        toggleMenuItem?.state = active ? .on : .off
        statusItem.button?.contentTintColor = active ? .controlAccentColor : nil
    }

    @objc private func toggleAwake() {
        appState.toggleAwake()
    }

    @objc private func showSettingsWindow() {
        if settingsWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 320, height: 240),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = "StayAwake Settings"
            window.contentView = NSHostingView(rootView: SettingsView(appState: appState))
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
