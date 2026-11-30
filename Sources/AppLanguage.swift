import AppKit

enum AppLanguage {
    // macOS resolves an app's language from this key in the app's own defaults at launch,
    // and System Settings > Language & Region > Applications writes the same key.
    private static let key = "AppleLanguages"

    static var available: [String] {
        Bundle.main.localizations.filter { $0 != "Base" }.sorted()
    }

    /// The language chosen for this app, or nil when it follows the macOS language.
    static var selected: String? {
        let domain = Bundle.main.bundleIdentifier.flatMap(UserDefaults.standard.persistentDomain)
        let languages = domain?[key] as? [String]
        return languages?.first
    }

    /// The name of a language written in that language, e.g. "Italiano" for "it".
    static func name(of code: String) -> String {
        let locale = Locale(identifier: code)
        return locale.localizedString(forLanguageCode: code)?.capitalized(with: locale) ?? code
    }

    /// Stores the choice, nil meaning the macOS language, and relaunches the app to apply it.
    static func select(_ code: String?) {
        if let code {
            UserDefaults.standard.set([code], forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
        relaunch()
    }

    private static func relaunch() {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: configuration) { replacement, _ in
            guard replacement != nil else { return }
            DispatchQueue.main.async { NSApp.terminate(nil) }
        }
    }
}
