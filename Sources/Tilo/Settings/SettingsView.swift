import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var permission: AccessibilityPermission

    var body: some View {
        VStack(spacing: 0) {
            if !permission.isGranted {
                PermissionBanner(onRequest: permission.request).padding([.horizontal, .top])
            }
            TabView {
                ShortcutsView().tabItem { Text("Shortcuts") }
                GeneralView().tabItem { Text("General") }
            }
            .padding()
        }
        .frame(width: 480, height: 620)
    }
}

private struct PermissionBanner: View {
    let onRequest: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.yellow)
            Text("Tilo needs Accessibility permission to move windows.")
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button("Grant Access…", action: onRequest)
        }
        .padding(10)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
    }
}
