import SwiftUI

struct ContentView: View {
    @StateObject private var vm = VaultManager.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                Image(systemName: "diamond.fill")
                    .foregroundStyle(.purple)
                    .font(.title2)
                Text("Obsidian Notes Widget")
                    .font(.headline)
            }

            Divider()

            // Vault
            VStack(alignment: .leading, spacing: 6) {
                Label("Vault", systemImage: "folder")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack {
                    Text(vm.vaultURL?.abbreviatingWithTilde ?? "Not set")
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(vm.vaultURL == nil ? .red : .primary)
                        .lineLimit(1)
                        .truncationMode(.head)
                    Spacer()
                    Button("Change…") { vm.selectVault() }
                }
            }

            Divider()

            // Mode
            VStack(alignment: .leading, spacing: 6) {
                Label("Display mode", systemImage: "rectangle.3.group")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Picker("Mode", selection: $vm.settings.mode) {
                    ForEach(WidgetSettings.Mode.allCases, id: \.self) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: vm.settings.mode) { vm.saveSettings() }
            }

            // Pinned note path (only in pinned mode)
            if vm.settings.mode == .pinned {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Pinned note (relative path)", systemImage: "pin")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextField("e.g. welcome.md", text: $vm.settings.pinnedNotePath)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { vm.saveSettings() }
                }
            }

            // Note count (only in recent mode)
            if vm.settings.mode == .recent {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Notes to show: \(vm.settings.noteCount)", systemImage: "list.bullet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Slider(value: Binding(
                        get: { Double(vm.settings.noteCount) },
                        set: { vm.settings.noteCount = Int($0) }
                    ), in: 3...15, step: 1)
                    .onChange(of: vm.settings.noteCount) { vm.saveSettings() }
                }
            }

            Divider()

            // Sync
            HStack {
                if let ts = vm.lastSynced {
                    Text("Last synced \(ts, style: .relative) ago")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Not synced yet")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    Task { await vm.sync() }
                } label: {
                    if vm.isSyncing {
                        ProgressView().controlSize(.small)
                    } else {
                        Label("Sync Now", systemImage: "arrow.clockwise")
                    }
                }
                .disabled(vm.vaultURL == nil || vm.isSyncing)
            }

            // Notes preview
            if !vm.cache.recent.isEmpty {
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(vm.cache.recent.count) notes indexed")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ForEach(vm.cache.recent.prefix(3)) { note in
                        Text("· \(note.title)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding(20)
        .frame(width: 380)
        .task { await vm.sync() }
    }
}

private extension URL {
    var abbreviatingWithTilde: String {
        path.replacingOccurrences(
            of: FileManager.default.homeDirectoryForCurrentUser.path, with: "~"
        )
    }
}
