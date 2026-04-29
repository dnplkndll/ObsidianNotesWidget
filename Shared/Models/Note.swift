import Foundation

struct Note: Codable, Identifiable {
    var id: String { path }
    let path: String
    let title: String
    let preview: String
    let content: String
    let modified: Date
}

struct NoteCache: Codable {
    let vaultName: String
    let recent: [Note]
    let daily: Note?
    let pinned: Note?
    let indexedAt: Date

    static let empty = NoteCache(
        vaultName: "Obsidian",
        recent: [],
        daily: nil,
        pinned: nil,
        indexedAt: .distantPast
    )
}

struct WidgetSettings: Codable {
    var mode: Mode = .recent
    var noteCount: Int = 8
    var pinnedNotePath: String = ""

    enum Mode: String, Codable, CaseIterable {
        case recent = "Recent"
        case daily  = "Daily"
        case pinned = "Pinned"
    }
}
