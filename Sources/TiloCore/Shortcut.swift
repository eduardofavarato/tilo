public struct Shortcut: Codable, Hashable, Sendable {
    public struct Modifiers: OptionSet, Codable, Hashable, Sendable {
        public let rawValue: UInt32
        public init(rawValue: UInt32) { self.rawValue = rawValue }

        public static let control = Modifiers(rawValue: 1 << 0)
        public static let option = Modifiers(rawValue: 1 << 1)
        public static let shift = Modifiers(rawValue: 1 << 2)
        public static let command = Modifiers(rawValue: 1 << 3)

        /// Symbols in the order macOS menus use.
        public var symbols: String {
            let ordered: [(Modifiers, String)] = [
                (.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘"),
            ]
            return ordered.filter { contains($0.0) }.map(\.1).joined()
        }
    }

    /// Hardware-independent virtual key code (`kVK_*`).
    public let keyCode: UInt32
    public let modifiers: Modifiers

    public init(keyCode: UInt32, modifiers: Modifiers) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    /// Shift alone would hijack regular typing.
    public var isValid: Bool {
        !modifiers.isDisjoint(with: [.control, .option, .command])
    }
}
