import WidgetKit
import SwiftUI

struct NoteEntry: TimelineEntry {
    let date: Date
    let cache: NoteCache
    let settings: WidgetSettings
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> NoteEntry {
        NoteEntry(
            date: Date(),
            cache: NoteCache(
                vaultName: "Obsidian",
                recent: [
                    Note(path: "welcome.md", title: "Welcome", preview: "This is your vault.", content: "", modified: Date()),
                    Note(path: "notes.md",   title: "Notes",   preview: "Some notes here.",   content: "", modified: Date()),
                ],
                daily: nil,
                pinned: nil,
                indexedAt: Date()
            ),
            settings: WidgetSettings()
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (NoteEntry) -> Void) {
        completion(NoteEntry(date: Date(), cache: AppGroup.loadCache(), settings: AppGroup.loadSettings()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NoteEntry>) -> Void) {
        let entry = NoteEntry(date: Date(), cache: AppGroup.loadCache(), settings: AppGroup.loadSettings())
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}
