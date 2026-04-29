import Foundation
import AppKit
import WidgetKit

@MainActor
final class VaultManager: ObservableObject {
    static let shared = VaultManager()

    @Published var vaultURL: URL?
    @Published var cache: NoteCache = .empty
    @Published var settings: WidgetSettings = AppGroup.loadSettings()
    @Published var lastSynced: Date?
    @Published var isSyncing = false

    private let defaultVaultPath = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("obsidian/dkendall/dkendall")

    private init() {
        resolveVault()
    }

    func resolveVault() {
        // Try security-scoped bookmark first
        if let data = AppGroup.defaults.data(forKey: AppGroup.bookmarkKey) {
            var isStale = false
            if let url = try? URL(
                resolvingBookmarkData: data,
                options: .withSecurityScope,
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            ) {
                _ = url.startAccessingSecurityScopedResource()
                vaultURL = url
                if isStale { saveBookmark(url: url) }
                cache = AppGroup.loadCache()
                lastSynced = cache.indexedAt == .distantPast ? nil : cache.indexedAt
                return
            }
        }
        // Fall back to default path (no sandbox restriction on ~/obsidian)
        if FileManager.default.fileExists(atPath: defaultVaultPath.path) {
            vaultURL = defaultVaultPath
            cache = AppGroup.loadCache()
            lastSynced = cache.indexedAt == .distantPast ? nil : cache.indexedAt
        }
    }

    func selectVault() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Select your Obsidian vault folder"
        panel.prompt = "Select"

        guard panel.runModal() == .OK, let url = panel.url else { return }
        saveBookmark(url: url)
        vaultURL = url
        Task { await sync() }
    }

    func sync() async {
        guard let vault = vaultURL else { return }
        isSyncing = true
        let s = settings
        let newCache = await Task.detached(priority: .utility) {
            NoteIndexer.index(vault: vault, settings: s)
        }.value
        try? AppGroup.saveCache(newCache)
        cache = newCache
        lastSynced = Date()
        isSyncing = false
        WidgetCenter.shared.reloadAllTimelines()
    }

    func saveSettings() {
        AppGroup.saveSettings(settings)
        Task { await sync() }
    }

    private func saveBookmark(url: URL) {
        let data = try? url.bookmarkData(
            options: .withSecurityScope,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )
        AppGroup.defaults.set(data, forKey: AppGroup.bookmarkKey)
    }
}
