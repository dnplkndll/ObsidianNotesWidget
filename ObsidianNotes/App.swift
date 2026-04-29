import SwiftUI

@main
struct ObsidianNotesApp: App {
    var body: some Scene {
        MenuBarExtra("Obsidian Notes Widget", systemImage: "diamond.fill") {
            ContentView()
        }
        .menuBarExtraStyle(.window)
    }
}
