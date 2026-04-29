import Foundation

enum NoteIndexer {
    static func index(vault: URL, settings: WidgetSettings) -> NoteCache {
        let vaultName = vault.lastPathComponent
        let today = ISO8601DateFormatter.yyyyMMdd.string(from: Date())

        let allFiles = findMarkdownFiles(in: vault)

        // Recent: top N by modification date
        let recentFiles = allFiles
            .sorted { ($0.modified ?? .distantPast) > ($1.modified ?? .distantPast) }
            .prefix(settings.noteCount)
        let recent = recentFiles.map { makeNote(url: $0.url, vault: vault) }

        // Daily note
        let dailyURL = vault.appendingPathComponent("\(today).md")
        let daily = FileManager.default.fileExists(atPath: dailyURL.path)
            ? makeNote(url: dailyURL, vault: vault)
            : nil

        // Pinned note
        var pinned: Note? = nil
        if !settings.pinnedNotePath.isEmpty {
            let pinnedURL = vault.appendingPathComponent(settings.pinnedNotePath)
            if FileManager.default.fileExists(atPath: pinnedURL.path) {
                pinned = makeNote(url: pinnedURL, vault: vault)
            }
        }

        return NoteCache(
            vaultName: vaultName,
            recent: Array(recent),
            daily: daily,
            pinned: pinned,
            indexedAt: Date()
        )
    }

    private struct FileEntry {
        let url: URL
        let modified: Date?
    }

    private static func findMarkdownFiles(in vault: URL) -> [FileEntry] {
        guard let enumerator = FileManager.default.enumerator(
            at: vault,
            includingPropertiesForKeys: [.contentModificationDateKey, .isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }

        var results: [FileEntry] = []
        for case let url as URL in enumerator {
            guard url.pathExtension == "md" else { continue }
            // Skip .obsidian/ directory
            if url.pathComponents.contains(".obsidian") { continue }
            let modified = try? url.resourceValues(forKeys: [.contentModificationDateKey])
                .contentModificationDate
            results.append(FileEntry(url: url, modified: modified))
        }
        return results
    }

    private static func makeNote(url: URL, vault: URL) -> Note {
        let raw = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        let lines = raw.components(separatedBy: .newlines)

        let title = extractTitle(lines: lines, url: url)
        let preview = extractPreview(lines: lines)
        let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey])
            .contentModificationDate) ?? Date()
        let rel = String(url.path.dropFirst(vault.path.count + 1))

        return Note(path: rel, title: title, preview: preview, content: raw, modified: modified)
    }

    private static func extractTitle(lines: [String], url: URL) -> String {
        // Skip YAML frontmatter
        var inFrontmatter = false
        var passedFrontmatter = false
        for line in lines {
            if line == "---" {
                if !passedFrontmatter { inFrontmatter.toggle() }
                if !inFrontmatter { passedFrontmatter = true }
                continue
            }
            if inFrontmatter { continue }
            if line.hasPrefix("# ") {
                return String(line.dropFirst(2)).trimmingCharacters(in: .whitespaces)
            }
        }
        return url.deletingPathExtension().lastPathComponent
    }

    private static func extractPreview(lines: [String]) -> String {
        var inFrontmatter = false
        var passedFrontmatter = false
        for line in lines {
            if line == "---" {
                if !passedFrontmatter { inFrontmatter.toggle() }
                if !inFrontmatter { passedFrontmatter = true }
                continue
            }
            if inFrontmatter { continue }
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") || trimmed.hasPrefix("```") { continue }
            let stripped = trimmed
                .replacingOccurrences(of: #"\*\*(.+?)\*\*"#, with: "$1", options: .regularExpression)
                .replacingOccurrences(of: #"\*(.+?)\*"#, with: "$1", options: .regularExpression)
                .replacingOccurrences(of: #"\[(.+?)\]\(.+?\)"#, with: "$1", options: .regularExpression)
            let preview = String(stripped.prefix(90))
            if !preview.isEmpty { return preview }
        }
        return ""
    }
}

private extension ISO8601DateFormatter {
    static let yyyyMMdd: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}
