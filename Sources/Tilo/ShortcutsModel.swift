import AppKit
import TiloCore

/// Owns the shortcut map and keeps storage, hot keys and UI in sync.
@MainActor
final class ShortcutsModel: ObservableObject {
    struct Failure: Equatable {
        let action: WindowAction
        let message: String
    }

    @Published private(set) var shortcuts: ShortcutMap
    @Published private(set) var recordingAction: WindowAction?
    @Published private(set) var failure: Failure?

    private static let escapeKeyCode: UInt16 = 53
    private let store: ShortcutStore
    private let hotKeys: HotKeyCenter
    private var keyMonitor: Any?

    init(store: ShortcutStore, onPress: @escaping (WindowAction) -> Void) {
        self.store = store
        hotKeys = HotKeyCenter(onPress: onPress)
        shortcuts = store.load()
    }

    func activate() {
        let rejected = hotKeys.register(shortcuts)
        if let action = WindowAction.allCases.first(where: rejected.contains) {
            failure = Failure(action: action, message: "macOS refused this shortcut")
        }
    }

    func clear(_ action: WindowAction) {
        update(action, to: nil)
    }

    /// Hot keys are suspended while recording so that taken shortcuts reach the recorder.
    func startRecording(_ action: WindowAction) {
        endRecording()
        recordingAction = action
        hotKeys.unregisterAll()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            MainActor.assumeIsolated { self?.record(event) }
            return nil
        }
    }

    func stopRecording() {
        guard recordingAction != nil else { return }
        endRecording()
        activate()
    }

    private func endRecording() {
        recordingAction = nil
        failure = nil
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
    }

    private func record(_ event: NSEvent) {
        guard let action = recordingAction, !event.isARepeat else { return }
        let shortcut = Shortcut(event: event)
        if event.keyCode == Self.escapeKeyCode, shortcut.modifiers.isEmpty {
            stopRecording()
        } else if !shortcut.isValid {
            failure = Failure(action: action, message: "Include ⌃, ⌥ or ⌘")
        } else if let owner = shortcuts.first(where: { $0.value == shortcut && $0.key != action })?.key {
            failure = Failure(action: action, message: "Already used by \(owner.title)")
        } else {
            update(action, to: shortcut)
        }
    }

    private func update(_ action: WindowAction, to shortcut: Shortcut?) {
        endRecording()
        shortcuts[action] = shortcut
        activate()
        do {
            try store.save(shortcuts)
        } catch {
            NSApp.presentError(error)
        }
    }
}
