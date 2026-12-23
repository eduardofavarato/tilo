import AppKit
import ApplicationServices

@MainActor
final class TitleBarDoubleClickMonitor {
    /// Anything else under the cursor (buttons, tabs, text fields) keeps its own double-click.
    private static let titleBarRoles: Set<String> = [
        kAXWindowRole, kAXToolbarRole, kAXGroupRole, kAXTabGroupRole, kAXStaticTextRole,
    ]

    private let onDoubleClick: (AccessibilityElement) -> Void
    private var monitor: Any?

    init(onDoubleClick: @escaping (AccessibilityElement) -> Void) {
        self.onDoubleClick = onDoubleClick
    }

    func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseUp) { [weak self] event in
            guard event.clickCount == 2, let location = event.cgEvent?.location else { return }
            MainActor.assumeIsolated { self?.handleDoubleClick(at: location) }
        }
    }

    private func handleDoubleClick(at point: CGPoint) {
        guard let element = AccessibilityElement.at(point),
              let role = element.role, Self.titleBarRoles.contains(role),
              let window = element.window,
              let titleBar = titleBarFrame(of: window), titleBar.contains(point)
        else { return }
        onDoubleClick(window)
    }

    /// The close button is vertically centered in the title bar, which gives away its height.
    private func titleBarFrame(of window: AccessibilityElement) -> CGRect? {
        guard let frame = window.frame, let button = window.closeButton?.frame else { return nil }
        let height = 2 * (button.midY - frame.minY)
        return CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: height)
    }
}
