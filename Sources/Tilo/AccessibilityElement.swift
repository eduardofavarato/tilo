import AppKit
import ApplicationServices

/// Thin typed wrapper over AXUIElement. Coordinates are global with y growing downwards.
struct AccessibilityElement: Hashable {
    private static let messagingTimeout: Float = 1
    private let element: AXUIElement

    private init(_ element: AXUIElement) {
        self.element = element
        // Keeps a hung app from freezing Tilo for the default 6 seconds.
        AXUIElementSetMessagingTimeout(element, Self.messagingTimeout)
    }

    static func application(pid: pid_t) -> AccessibilityElement {
        AccessibilityElement(AXUIElementCreateApplication(pid))
    }

    static func focusedWindow() -> AccessibilityElement? {
        guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
        return application(pid: app.processIdentifier).element(kAXFocusedWindowAttribute)
    }

    static func at(_ point: CGPoint) -> AccessibilityElement? {
        var result: AXUIElement?
        let status = AXUIElementCopyElementAtPosition(
            AXUIElementCreateSystemWide(), Float(point.x), Float(point.y), &result
        )
        guard status == .success, let result else { return nil }
        return AccessibilityElement(result)
    }

    var role: String? { value(kAXRoleAttribute) as? String }
    var isFullScreen: Bool { value("AXFullScreen") as? Bool ?? false }
    var closeButton: AccessibilityElement? { element(kAXCloseButtonAttribute) }

    var window: AccessibilityElement? {
        role == kAXWindowRole ? self : element(kAXWindowAttribute)
    }

    var frame: CGRect? {
        guard let origin: CGPoint = geometry(kAXPositionAttribute, .cgPoint, initial: .zero),
              let size: CGSize = geometry(kAXSizeAttribute, .cgSize, initial: .zero)
        else { return nil }
        return CGRect(origin: origin, size: size)
    }

    func setPosition(_ position: CGPoint) {
        setGeometry(kAXPositionAttribute, .cgPoint, position)
    }

    func setSize(_ size: CGSize) {
        setGeometry(kAXSizeAttribute, .cgSize, size)
    }

    /// Apps animate frame changes while this flag is on, which breaks consecutive updates.
    func withoutEnhancedUserInterface(_ body: () -> Void) {
        let attribute = "AXEnhancedUserInterface"
        var pid: pid_t = 0
        AXUIElementGetPid(element, &pid)
        let app = Self.application(pid: pid)
        guard app.value(attribute) as? Bool == true else { return body() }
        AXUIElementSetAttributeValue(app.element, attribute as CFString, kCFBooleanFalse)
        body()
        AXUIElementSetAttributeValue(app.element, attribute as CFString, kCFBooleanTrue)
    }

    private func value(_ attribute: String) -> CFTypeRef? {
        var result: CFTypeRef?
        AXUIElementCopyAttributeValue(element, attribute as CFString, &result)
        return result
    }

    private func element(_ attribute: String) -> AccessibilityElement? {
        guard let value = value(attribute), CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return AccessibilityElement(unsafeDowncast(value, to: AXUIElement.self))
    }

    private func geometry<T: BitwiseCopyable>(_ attribute: String, _ type: AXValueType, initial: T) -> T? {
        guard let value = value(attribute), CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        var result = initial
        return AXValueGetValue(unsafeDowncast(value, to: AXValue.self), type, &result) ? result : nil
    }

    private func setGeometry<T: BitwiseCopyable>(_ attribute: String, _ type: AXValueType, _ newValue: T) {
        var newValue = newValue
        guard let value = AXValueCreate(type, &newValue) else { return }
        AXUIElementSetAttributeValue(element, attribute as CFString, value)
    }
}
