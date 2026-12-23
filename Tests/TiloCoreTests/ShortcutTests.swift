import Foundation
import Testing
@testable import TiloCore

@Suite struct ShortcutTests {
    let defaults: UserDefaults
    let suite = "TiloTests-\(UUID().uuidString)"

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suite))
    }

    @Test func missingDataLoadsDefaults() {
        #expect(ShortcutStore(defaults: defaults).load() == ShortcutStore.defaultShortcuts)
    }

    @Test func savedShortcutsRoundTrip() throws {
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = ShortcutStore(defaults: defaults)
        let shortcuts: ShortcutMap = [.leftHalf: Shortcut(keyCode: 123, modifiers: [.control, .option])]
        try store.save(shortcuts)
        #expect(store.load() == shortcuts)
        try store.save([:])
        #expect(store.load().isEmpty)
    }

    @Test func unknownActionsAreIgnored() {
        defer { defaults.removePersistentDomain(forName: suite) }
        let json = #"{"futureAction":{"keyCode":1,"modifiers":8},"maximize":{"keyCode":2,"modifiers":8}}"#
        defaults.set(Data(json.utf8), forKey: "shortcuts")
        #expect(ShortcutStore(defaults: defaults).load() == [.maximize: Shortcut(keyCode: 2, modifiers: .command)])
    }

    @Test func requiresNonShiftModifier() {
        #expect(!Shortcut(keyCode: 0, modifiers: []).isValid)
        #expect(!Shortcut(keyCode: 0, modifiers: .shift).isValid)
        #expect(Shortcut(keyCode: 0, modifiers: [.shift, .command]).isValid)
    }

    @Test func modifierSymbolsUseMacOrder() {
        #expect(Shortcut.Modifiers([.command, .shift, .option, .control]).symbols == "⌃⌥⇧⌘")
    }
}
