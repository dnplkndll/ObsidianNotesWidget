import SwiftUI

struct DailyNoteView: View {
    let entry: NoteEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if let note = entry.cache.daily {
                ScrollView { contentLines(note.content) }
            } else {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 6) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.title2)
                            .foregroundStyle(.tertiary)
                        Text("No daily note for today")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(entry.cache.indexedAt == .distantPast ? "" : ISO8601DateFormatter.today)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                }
                Spacer()
            }
        }
    }

    private var header: some View {
        HStack {
            Image(systemName: "calendar")
                .font(.caption2)
            Text("Daily Note")
                .font(.caption2)
                .fontWeight(.semibold)
            Spacer()
            Text(ISO8601DateFormatter.today)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .foregroundStyle(.secondary)
        .padding(.bottom, 6)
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
                .font(.caption).foregroundStyle(.secondary)
                .strikethrough()
        } else if line.hasPrefix("- [ ] ") {
            Label(String(line.dropFirst(6)), systemImage: "circle")
                .font(.caption)
        } else if line.hasPrefix("- ") {
            Text("• \(line.dropFirst(2))")
                .font(.caption)
        } else if line.trimmingCharacters(in: .whitespaces).isEmpty {
            Spacer().frame(height: 4)
        } else {
            Text(line)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private extension ISO8601DateFormatter {
    static var today: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}
