import Foundation

enum AppGroup {
    static let id = "group.com.ledoweb.obsidian-widget"
    static let bookmarkKey = "vaultBookmark"
    static let settingsKey = "widgetSettings"

    static var containerURL: URL {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: id)!
    }

    static var cacheURL: URL {
        containerURL.appendingPathComponent("NoteCache.json")
    }

    static var defaults: UserDefaults {
        UserDefaults(suiteName: id)!
    }

    static func loadCache() -> NoteCache {
        guard let data = try? Data(contentsOf: cacheURL),
              let cache = try? JSONDecoder().decode(NoteCache.self, from: data)
        else { return .empty }
        return cache
    }

    static func saveCache(_ cache: NoteCache) throws {
        let data = try JSONEncoder().encode(cache)
        try data.write(to: cacheURL, options: .atomic)
    }

    static func loadSettings() -> WidgetSettings {
        guard let data = defaults.data(forKey: settingsKey),
              let s = try? JSONDecoder().decode(WidgetSettings.self, from: data)
        else { return WidgetSettings() }
        return s
    }

    static func saveSettings(_ s: WidgetSettings) {
        if let data = try? JSONEncoder().encode(s) {
            defaults.set(data, forKey: settingsKey)
        }
    }
}
