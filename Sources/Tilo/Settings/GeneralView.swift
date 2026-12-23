import ServiceManagement
import SwiftUI

struct GeneralView: View {
    @EnvironmentObject private var preferences: Preferences
    @EnvironmentObject private var loginItem: LoginItem
    @State private var hasNativeDoubleClick = SystemSettings.hasNativeTitleBarDoubleClick

    var body: some View {
        Form {
            Section("Windows") {
                Toggle("Double-click window title bar to maximize/restore", isOn: $preferences.maximizeOnDoubleClick)
                if preferences.maximizeOnDoubleClick && hasNativeDoubleClick {
                    Notice("macOS also reacts to title bar double-clicks. Turn that off in Desktop & Dock.") {
                        SystemSettings.open(.desktopAndDock)
                    }
                }
                Toggle("Preserve maximize state when moving across displays", isOn: $preferences.preserveMaximized)
            }
            Section("Startup") {
                Toggle("Launch on login", isOn: Binding(
                    get: { loginItem.status == .enabled },
                    set: { loginItem.setEnabled($0) }
                ))
                if loginItem.status == .requiresApproval {
                    Notice("Allow Tilo in Login Items to finish.") {
                        SMAppService.openSystemSettingsLoginItems()
                    }
                } else if let message = loginItem.errorMessage {
                    Text(message).font(.callout).foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            hasNativeDoubleClick = SystemSettings.hasNativeTitleBarDoubleClick
        }
    }
}

private struct Notice: View {
    let message: String
    let onOpen: () -> Void

    init(_ message: String, onOpen: @escaping () -> Void) {
        self.message = message
        self.onOpen = onOpen
    }

    var body: some View {
        HStack {
            Text(message).font(.callout).foregroundStyle(.secondary)
            Spacer()
            Button("Open…", action: onOpen)
        }
    }
}
