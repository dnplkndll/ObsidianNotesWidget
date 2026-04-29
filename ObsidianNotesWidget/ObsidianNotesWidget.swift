import WidgetKit
import SwiftUI

struct ObsidianNotesWidgetEntryView: View {
    let entry: NoteEntry

    var body: some View {
        Group {
            switch entry.settings.mode {
            case .recent: RecentNotesView(entry: entry)
            case .daily:  DailyNoteView(entry: entry)
            case .pinned: PinnedNoteView(entry: entry)
            }
        }
        .padding(14)
        .containerBackground(for: .widget) {
            Color(nsColor: .windowBackgroundColor)
        }
    }
}

struct ObsidianNotesWidgetDef: Widget {
    let kind = "ObsidianNotesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            ObsidianNotesWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Obsidian Notes")
        .description("Recent notes, daily note, or pinned note from your Obsidian vault.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

@main
struct ObsidianNotesWidgetBundle: WidgetBundle {
    var body: some Widget {
        ObsidianNotesWidgetDef()
    }
}
