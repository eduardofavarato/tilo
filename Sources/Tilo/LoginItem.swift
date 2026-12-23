import ServiceManagement

@MainActor
final class LoginItem: ObservableObject {
    private static let configuredKey = "didConfigureLoginItem"

    private let defaults: UserDefaults
    @Published private(set) var status = SMAppService.mainApp.status
    @Published private(set) var errorMessage: String?

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    func enableOnFirstLaunch() {
        guard !defaults.bool(forKey: Self.configuredKey) else { return }
        defaults.set(true, forKey: Self.configuredKey)
        setEnabled(true)
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        refresh()
    }

    func refresh() {
        status = SMAppService.mainApp.status
    }
}
