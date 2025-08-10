import Foundation

public final class PreferencesManager {
    private let defaults: UserDefaults
    private let autoLaunchKey = "autoLaunchOpenEmu"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        registerDefaults()
    }

    private func registerDefaults() {
        defaults.register(defaults: [autoLaunchKey: true])
    }

    public var autoLaunchOpenEmu: Bool {
        get { defaults.bool(forKey: autoLaunchKey) }
        set { defaults.set(newValue, forKey: autoLaunchKey) }
    }
}
