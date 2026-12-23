import AppKit
import SwiftUI

@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private let preferences: Preferences
    private let permission: AccessibilityPermission
    private let loginItem: LoginItem
    private let shortcuts: ShortcutsModel
    private lazy var window = makeWindow()

    init(
        preferences: Preferences, permission: AccessibilityPermission,
        loginItem: LoginItem, shortcuts: ShortcutsModel
    ) {
        self.preferences = preferences
        self.permission = permission
        self.loginItem = loginItem
        self.shortcuts = shortcuts
    }

    func show() {
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    /// Permission and login item can change in System Settings while Tilo is in the background.
    func windowDidBecomeKey(_ notification: Notification) {
        permission.refresh()
        loginItem.refresh()
    }

    func windowDidResignKey(_ notification: Notification) {
        shortcuts.stopRecording()
    }

    private func makeWindow() -> NSWindow {
        let view = SettingsView()
            .environmentObject(preferences)
            .environmentObject(permission)
            .environmentObject(loginItem)
            .environmentObject(shortcuts)
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = "Tilo"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }
}
