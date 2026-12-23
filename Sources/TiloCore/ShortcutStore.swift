import Foundation

public typealias ShortcutMap = [WindowAction: Shortcut]

/// Persists shortcuts as JSON in user defaults.
public struct ShortcutStore {
    public static let defaultShortcuts: ShortcutMap = [
        .maximize: Shortcut(keyCode: 126, modifiers: [.shift, .command]), // Up arrow
        .almostMaximize: Shortcut(keyCode: 126, modifiers: [.control, .option, .command]),
        .nextDisplay: Shortcut(keyCode: 30, modifiers: [.control, .option, .command]), // ]
        .previousDisplay: Shortcut(keyCode: 33, modifiers: [.control, .option, .command]), // [
    ]

    private static let key = "shortcuts"
    private let defaults: UserDefaults

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    /// Unknown actions are ignored, so older builds can read newer data.
    public func load() -> ShortcutMap {
        guard let data = defaults.data(forKey: Self.key),
              let stored = try? JSONDecoder().decode([String: Shortcut].self, from: data)
        else { return Self.defaultShortcuts }
        return ShortcutMap(uniqueKeysWithValues: stored.compactMap { name, shortcut in
            WindowAction(rawValue: name).map { ($0, shortcut) }
        })
    }

    public func save(_ shortcuts: ShortcutMap) throws {
        let named = Dictionary(uniqueKeysWithValues: shortcuts.map { ($0.key.rawValue, $0.value) })
        defaults.set(try JSONEncoder().encode(named), forKey: Self.key)
    }
}
