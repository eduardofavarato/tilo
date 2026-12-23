import AppKit

enum SystemSettings {
    enum Pane: String {
        case accessibility = "com.apple.preference.security?Privacy_Accessibility"
        case desktopAndDock = "com.apple.Desktop-Settings.extension"
    }

    @MainActor
    static func open(_ pane: Pane) {
        guard let url = URL(string: "x-apple.systempreferences:\(pane.rawValue)") else { return }
        NSWorkspace.shared.open(url)
    }

    /// True when macOS itself also reacts to a title bar double-click. Unset means enabled.
    static var hasNativeTitleBarDoubleClick: Bool {
        UserDefaults.standard.string(forKey: "AppleActionOnDoubleClick") != "None"
    }
}
