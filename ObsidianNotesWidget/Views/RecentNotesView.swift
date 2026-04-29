import SwiftUI
import WidgetKit

struct RecentNotesView: View {
    let entry: NoteEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        let notes = entry.cache.recent.prefix(family == .systemMedium ? 4 : 8)

        VStack(alignment: .leading, spacing: 0) {
            header
            ForEach(Array(notes.enumerated()), id: \.element.id) { i, note in
                if i > 0 { Divider().opacity(0.3) }
                noteRow(note)
            }
            if notes.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 6) {
                        Image(systemName: "doc.text")
                            .font(.title2)
                            .foregroundStyle(.tertiary)
                        Text("No notes found")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                Spacer()
            }
        }
    }

    private var header: some View {
        HStack {
            Image(systemName: "clock")
                .font(.caption2)
            Text("Recent Notes")
                .font(.caption2)
                .fontWeight(.semibold)
            Spacer()
            Text(entry.cache.vaultName)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .foregroundStyle(.secondary)
        .padding(.bottom, 6)
    }

    private func noteRow(_ note: Note) -> some View {
        Link(destination: obsidianURL(note)) {
            VStack(alignment: .leading, spacing: 2) {
                Text(note.title)
                    .font(.callout)
                    .fontWeight(.medium)
                    .lineLimit(1)
                if !note.preview.isEmpty {
                    Text(note.preview)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 5)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func obsidianURL(_ note: Note) -> URL {
        let vault = entry.cache.vaultName
        let file = note.path.replacingOccurrences(of: ".md", with: "")
        let encoded = file.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? file
        return URL(string: "obsidian://open?vault=\(vault)&file=\(encoded)") ?? URL(string: "obsidian://")!
    }
}
