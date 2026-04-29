import SwiftUI

struct PinnedNoteView: View {
    let entry: NoteEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if entry.settings.pinnedNotePath.isEmpty {
                emptyState(icon: "pin", message: "No pinned note", hint: "Set a note path in the menu bar app")
            } else if let note = entry.cache.pinned {
                contentLines(note.content)
            } else {
                emptyState(icon: "exclamationmark.triangle", message: "Note not found", hint: entry.settings.pinnedNotePath)
            }
        }
    }

    private var header: some View {
        HStack {
            Image(systemName: "pin.fill")
                .font(.caption2)
            Text(entry.cache.pinned?.title ?? "Pinned Note")
                .font(.caption2)
                .fontWeight(.semibold)
                .lineLimit(1)
            Spacer()
            Text(entry.cache.vaultName)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .foregroundStyle(.secondary)
        .padding(.bottom, 6)
    }

    private func emptyState(icon: String, message: String, hint: String) -> some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundStyle(.tertiary)
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(hint)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
                Spacer()
            }
            Spacer()
        }
    }

    @ViewBuilder
    private func contentLines(_ content: String) -> some View {
        let lines = content
            .components(separatedBy: .newlines)
            .filter { !$0.hasPrefix("---") }
            .prefix(25)

        VStack(alignment: .leading, spacing: 2) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                renderLine(line)
            }
        }
    }

    @ViewBuilder
    private func renderLine(_ line: String) -> some View {
        if line.hasPrefix("## ") || line.hasPrefix("# ") {
            Text(line.replacingOccurrences(of: #"^#{1,3} "#, with: "", options: .regularExpression))
                .font(.callout).fontWeight(.semibold)
                .padding(.top, 4)
        } else if line.hasPrefix("- [x] ") {
            Label(String(line.dropFirst(6)), systemImage: "checkmark.circle.fill")
                .font(.caption).foregroundStyle(.secondary).strikethrough()
        } else if line.hasPrefix("- [ ] ") {
            Label(String(line.dropFirst(6)), systemImage: "circle")
                .font(.caption)
        } else if line.hasPrefix("- ") {
            Text("• \(line.dropFirst(2))").font(.caption)
        } else if line.trimmingCharacters(in: .whitespaces).isEmpty {
            Spacer().frame(height: 4)
        } else {
            Text(line).font(.caption).foregroundStyle(.secondary)
        }
    }
}
