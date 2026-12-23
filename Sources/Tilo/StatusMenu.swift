import AppKit
import TiloCore

@MainActor
final class StatusMenu: NSObject, NSMenuDelegate {
    private let shortcuts: ShortcutsModel
    private let onAction: (WindowAction) -> Void
    private let onSettings: () -> Void
    private var statusItem: NSStatusItem?

    init(
        shortcuts: ShortcutsModel,
        onAction: @escaping (WindowAction) -> Void,
        onSettings: @escaping () -> Void
    ) {
        self.shortcuts = shortcuts
        self.onAction = onAction
        self.onSettings = onSettings
    }

    func install() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "rectangle.split.2x1", accessibilityDescription: "Tilo")
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        statusItem = item
    }

    /// Rebuilt on every opening so that shortcuts are always current.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        for group in WindowAction.groups {
            group.forEach { menu.addItem(item(for: $0)) }
            menu.addItem(.separator())
        }
        menu.addItem(item("Settings…", #selector(openSettings)))
        menu.addItem(item("Quit Tilo", #selector(quit)))
    }

    private func item(for action: WindowAction) -> NSMenuItem {
        let item = item(action.title, #selector(performAction))
        item.image = ActionIcon.image(for: action)
        item.representedObject = action
        if let shortcut = shortcuts.shortcuts[action] {
            item.attributedTitle = title(action.title, shortcut: shortcut.displayName)
        }
        return item
    }

    private func item(_ title: String, _ selector: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: selector, keyEquivalent: "")
        item.target = self
        return item
    }

    /// Display only: a real key equivalent would compete with the global hot key.
    private func title(_ title: String, shortcut: String) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.tabStops = [NSTextTab(textAlignment: .right, location: 220)]
        let base: [NSAttributedString.Key: Any] = [.font: NSFont.menuFont(ofSize: 0), .paragraphStyle: paragraph]
        let result = NSMutableAttributedString(string: title + "\t", attributes: base)
        let secondary = base.merging([.foregroundColor: NSColor.secondaryLabelColor]) { $1 }
        result.append(NSAttributedString(string: shortcut, attributes: secondary))
        return result
    }

    @objc private func performAction(_ sender: NSMenuItem) {
        guard let action = sender.representedObject as? WindowAction else { return }
        onAction(action)
    }

    @objc private func openSettings() { onSettings() }
    @objc private func quit() { NSApp.terminate(nil) }
}
