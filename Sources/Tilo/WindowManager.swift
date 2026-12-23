import AppKit
import TiloCore

@MainActor
final class WindowManager {
    private let preferences: Preferences
    private var history = MaximizeHistory()

    init(preferences: Preferences) {
        self.preferences = preferences
    }

    func perform(_ action: WindowAction) {
        guard let window = AccessibilityElement.focusedWindow(), let context = context(of: window) else {
            NSSound.beep()
            return
        }
        switch action.placement {
        case .display(let offset):
            move(window, context, by: offset)
        case .centered(scale: 1):
            if !isMaximized(window, context) { maximize(window, context) }
        case let placement:
            guard let target = placement.frame(in: context.display.visibleFrame) else { return }
            apply(target, to: window, in: context.display)
        }
    }

    func toggleMaximize(_ window: AccessibilityElement) {
        guard let context = context(of: window) else { return }
        if isMaximized(window, context) {
            restore(window, context)
        } else {
            maximize(window, context)
        }
    }

    private struct Context {
        let frame: CGRect
        let display: Display
        let layout: DisplayLayout
    }

    private func context(of window: AccessibilityElement) -> Context? {
        let layout = DisplayLayout.current
        guard !window.isFullScreen, let frame = window.frame, let display = layout.display(for: frame) else {
            return nil
        }
        return Context(frame: frame, display: display, layout: layout)
    }

    /// Also matches windows that could not fill the display, such as terminals.
    private func isMaximized(_ window: AccessibilityElement, _ context: Context) -> Bool {
        FrameFitter.isClose(context.frame, context.display.visibleFrame)
            || history[window].map { FrameFitter.isClose(context.frame, $0.applied) } ?? false
    }

    private func maximize(_ window: AccessibilityElement, _ context: Context) {
        let applied = apply(context.display.visibleFrame, to: window, in: context.display)
        history[window] = .init(previous: context.frame, applied: applied)
    }

    private func restore(_ window: AccessibilityElement, _ context: Context) {
        guard let previous = history[window]?.previous else { return }
        history[window] = nil
        var target = previous
        if let origin = context.layout.display(for: previous), origin != context.display {
            target = FrameFitter.relocate(
                previous, from: origin.visibleFrame, to: context.display.visibleFrame
            )
        }
        setFrame(target, of: window)
    }

    private func move(_ window: AccessibilityElement, _ context: Context, by offset: Int) {
        guard let destination = context.layout.neighbor(of: context.display, offset: offset) else { return }
        let wasMaximized = isMaximized(window, context)
        if wasMaximized && preferences.preserveMaximized {
            let applied = apply(destination.visibleFrame, to: window, in: destination)
            history[window]?.applied = applied
            return
        }
        let target = FrameFitter.relocate(
            context.frame, from: context.display.visibleFrame, to: destination.visibleFrame, stretch: !wasMaximized
        )
        apply(target, to: window, in: destination)
    }

    /// Returns the frame the window actually ended up with.
    @discardableResult
    private func apply(_ target: CGRect, to window: AccessibilityElement, in display: Display) -> CGRect {
        setFrame(target, of: window)
        guard let actual = window.frame, !FrameFitter.isClose(actual, target) else { return target }
        let origin = FrameFitter.origin(forActualSize: actual.size, target: target, in: display.visibleFrame)
        window.setPosition(origin)
        return window.frame ?? CGRect(origin: origin, size: actual.size)
    }

    /// macOS limits a window's size by the display it is on, so size is set before and after moving.
    private func setFrame(_ frame: CGRect, of window: AccessibilityElement) {
        window.withoutEnhancedUserInterface {
            window.setSize(frame.size)
            window.setPosition(frame.origin)
            window.setSize(frame.size)
        }
    }
}

/// Frames of recently maximized windows. Bounded, since closed windows are never reported.
private struct MaximizeHistory {
    struct Entry {
        let previous: CGRect
        var applied: CGRect
    }

    private static let capacity = 100
    private var entries: [AccessibilityElement: Entry] = [:]
    private var order: [AccessibilityElement] = []

    subscript(window: AccessibilityElement) -> Entry? {
        get { entries[window] }
        set {
            if entries[window] == nil || newValue == nil { order.removeAll { $0 == window } }
            if entries[window] == nil, newValue != nil { order.append(window) }
            entries[window] = newValue
            if order.count > Self.capacity { entries[order.removeFirst()] = nil }
        }
    }
}
