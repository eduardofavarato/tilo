import Foundation

@MainActor
final class Preferences: ObservableObject {
    private enum Key {
        static let maximizeOnDoubleClick = "maximizeOnDoubleClick"
        static let preserveMaximized = "preserveMaximizedAcrossDisplays"
    }

    private let defaults: UserDefaults

    @Published var maximizeOnDoubleClick: Bool {
        didSet { defaults.set(maximizeOnDoubleClick, forKey: Key.maximizeOnDoubleClick) }
    }
    @Published var preserveMaximized: Bool {
        didSet { defaults.set(preserveMaximized, forKey: Key.preserveMaximized) }
    }

    init(defaults: UserDefaults) {
        defaults.register(defaults: [Key.maximizeOnDoubleClick: true, Key.preserveMaximized: true])
        self.defaults = defaults
        maximizeOnDoubleClick = defaults.bool(forKey: Key.maximizeOnDoubleClick)
        preserveMaximized = defaults.bool(forKey: Key.preserveMaximized)
    }
}
