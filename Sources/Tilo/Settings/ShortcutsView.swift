import SwiftUI
import TiloCore

struct ShortcutsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ForEach(WindowAction.groups, id: \.self) { group in
                    VStack(spacing: 6) {
                        ForEach(group, id: \.self) { ShortcutRow(action: $0) }
                    }
                }
            }
            .padding()
        }
    }
}

private struct ShortcutRow: View {
    @EnvironmentObject private var model: ShortcutsModel
    let action: WindowAction

    private var isRecording: Bool { model.recordingAction == action }
    private var shortcut: Shortcut? { model.shortcuts[action] }

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            HStack {
                Text(action.title).frame(maxWidth: .infinity, alignment: .trailing)
                Image(nsImage: ActionIcon.image(for: action)).frame(width: 24)
                Button(action: toggleRecording) {
                    Text(label).frame(width: 140)
                }
                Button { model.clear(action) } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Clear \(action.title) shortcut")
                .opacity(shortcut == nil ? 0 : 1)
                .disabled(shortcut == nil)
            }
            if let failure = model.failure, failure.action == action {
                Text(failure.message).font(.caption).foregroundStyle(.red)
            }
        }
    }

    private var label: String {
        isRecording ? "Type shortcut…" : shortcut?.displayName ?? "Record Shortcut"
    }

    private func toggleRecording() {
        if isRecording {
            model.stopRecording()
        } else {
            model.startRecording(action)
        }
    }
}
