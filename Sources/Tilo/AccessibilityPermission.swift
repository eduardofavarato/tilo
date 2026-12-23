import AppKit
import ApplicationServices

/// macOS sends no notification when this permission changes, so it is polled until granted.
@MainActor
final class AccessibilityPermission: ObservableObject {
    @Published private(set) var isGranted = AXIsProcessTrusted()
    private var timer: Timer?

    init() {
        if !isGranted { startPolling() }
    }

    /// Adds Tilo to the Accessibility list and shows the system prompt.
    func request() {
        // Literal value of kAXTrustedCheckOptionPrompt, a global `var` that Swift 6 rejects.
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        SystemSettings.open(.accessibility)
    }

    func refresh() {
        let granted = AXIsProcessTrusted()
        if granted != isGranted { isGranted = granted }
        if granted {
            timer?.invalidate()
            timer = nil
        } else if timer == nil {
            startPolling()
        }
    }

    private func startPolling() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }
}
