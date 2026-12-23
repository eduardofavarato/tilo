import Carbon.HIToolbox
import TiloCore

/// System-wide hot keys through Carbon, which needs no keyboard monitoring permission.
@MainActor
final class HotKeyCenter {
    private static let signature: OSType = 0x5449_4C4F // "TILO"

    private let onPress: (WindowAction) -> Void
    private var hotKeys: [EventHotKeyRef] = []
    private var isHandlerInstalled = false

    init(onPress: @escaping (WindowAction) -> Void) {
        self.onPress = onPress
    }

    /// Replaces all registered hot keys. Returns the actions macOS refused.
    func register(_ shortcuts: ShortcutMap) -> Set<WindowAction> {
        installHandler()
        unregisterAll()
        var rejected: Set<WindowAction> = []
        for (index, action) in WindowAction.allCases.enumerated() {
            guard let shortcut = shortcuts[action] else { continue }
            var hotKey: EventHotKeyRef?
            let status = RegisterEventHotKey(
                shortcut.keyCode, shortcut.modifiers.carbonFlags,
                EventHotKeyID(signature: Self.signature, id: UInt32(index)),
                GetApplicationEventTarget(), 0, &hotKey
            )
            if status == noErr, let hotKey {
                hotKeys.append(hotKey)
            } else {
                rejected.insert(action)
            }
        }
        return rejected
    }

    func unregisterAll() {
        hotKeys.forEach { UnregisterEventHotKey($0) }
        hotKeys.removeAll()
    }

    /// The center lives as long as the app, so the unretained pointer stays valid.
    private func installHandler() {
        guard !isHandlerInstalled else { return }
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed)
        )
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, context in
                guard let context else { return OSStatus(eventNotHandledErr) }
                var id = EventHotKeyID()
                let status = GetEventParameter(
                    event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                    nil, MemoryLayout<EventHotKeyID>.size, nil, &id
                )
                guard status == noErr else { return status }
                let center = Unmanaged<HotKeyCenter>.fromOpaque(context).takeUnretainedValue()
                let index = Int(id.id)
                MainActor.assumeIsolated { center.handlePress(at: index) }
                return noErr
            },
            1, &eventType, Unmanaged.passUnretained(self).toOpaque(), nil
        )
        isHandlerInstalled = status == noErr
    }

    private func handlePress(at index: Int) {
        guard WindowAction.allCases.indices.contains(index) else { return }
        onPress(WindowAction.allCases[index])
    }
}

extension Shortcut.Modifiers {
    fileprivate var carbonFlags: UInt32 {
        let flags: [(Shortcut.Modifiers, Int)] = [
            (.control, controlKey), (.option, optionKey), (.shift, shiftKey), (.command, cmdKey),
        ]
        return flags.reduce(0) { contains($1.0) ? $0 | UInt32($1.1) : $0 }
    }
}
