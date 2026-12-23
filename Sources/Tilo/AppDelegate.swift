import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let preferences = Preferences(defaults: .standard)
    private let permission = AccessibilityPermission()
    private let loginItem = LoginItem(defaults: .standard)
    private lazy var windowManager = WindowManager(preferences: preferences)
    private lazy var shortcuts = ShortcutsModel(store: .init(defaults: .standard)) { [weak self] action in
        self?.windowManager.perform(action)
    }
    private lazy var titleBarMonitor = TitleBarDoubleClickMonitor { [weak self] window in
        guard let self, preferences.maximizeOnDoubleClick else { return }
        windowManager.toggleMaximize(window)
    }
    private lazy var settingsWindow = SettingsWindowController(
        preferences: preferences, permission: permission, loginItem: loginItem, shortcuts: shortcuts
    )
    private lazy var statusMenu = StatusMenu(
        shortcuts: shortcuts,
        onAction: { [weak self] in self?.windowManager.perform($0) },
        onSettings: { [weak self] in self?.settingsWindow.show() }
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        loginItem.enableOnFirstLaunch()
        shortcuts.activate()
        titleBarMonitor.start()
        statusMenu.install()
        if !permission.isGranted { settingsWindow.show() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        settingsWindow.show()
        return false
    }
}
