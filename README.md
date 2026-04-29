# Obsidian Notes Widget

Native macOS WidgetKit app that displays your Obsidian vault notes in the **Notification Center widget panel** (the one with ecobee, calendar, etc.).

Three display modes switchable from a menu-bar settings app:

| Mode | Description |
|------|-------------|
| **Recent Notes** | Most recently modified notes — title + preview, click to open in Obsidian |
| **Daily Note** | Today's `YYYY-MM-DD.md` with headings, tasks (✓/○), and bullets rendered |
| **Pinned Note** | One specific note always visible — useful as a sticky note / scratchpad |

Widget sizes: Medium and Large.

## Requirements

- macOS 14 Sonoma or later
- Xcode 15+
- An Apple ID (free) for signing
- Obsidian vault on local filesystem

## Build & Run

```bash
git clone https://github.com/dnplkndll/ObsidianNotesWidget
cd ObsidianNotesWidget

# Install XcodeGen if needed
brew install xcodegen

# Generate the Xcode project
xcodegen generate

# Open in Xcode — set your Team in Signing & Capabilities for both targets
open ObsidianNotes.xcodeproj
```

In Xcode:
1. Select the `ObsidianNotes` target → **Signing & Capabilities** → set your Team
2. Do the same for `ObsidianNotesWidgetExtension`
3. Both targets must share the same **App Group**: `group.com.ledoweb.obsidian-widget`
   (Xcode will register this with Apple on first build)
4. Press ▶ Run

## Add the widget

1. Run the app — a diamond (⬡) icon appears in your menu bar
2. Click it to open the settings panel — your vault is auto-detected
3. Right-click the macOS desktop → **Edit Widgets** → search **Obsidian** → add Medium or Large

## Settings

All settings are in the menu-bar app (⬡ in the menu bar):

- **Vault path** — auto-detected at `~/obsidian/dkendall/dkendall`; click "Change…" to pick a different folder
- **Display mode** — Recent / Daily / Pinned
- **Pinned note** — relative path within vault, e.g. `welcome.md`
- **Note count** — how many notes to show in Recent mode (3–15)
- **Sync Now** — force re-index; widget updates within ~30 seconds

The widget re-indexes automatically every 30 minutes. Sync is triggered immediately on any setting change.

## Architecture

```
ObsidianNotes (menu-bar app)        App Group Container
 ├── VaultManager                   ~/Library/Group Containers/
 │    ├── security-scoped bookmark  group.com.ledoweb.obsidian-widget/
 │    └── NoteIndexer ─────────────▶ NoteCache.json
 └── ContentView (settings UI)
                                    ObsidianNotesWidget (extension)
                                     └── TimelineProvider ◀── reads NoteCache.json
```

Widget extensions cannot access arbitrary file paths directly. The menu-bar app reads the vault and writes a JSON cache to the shared App Group container; the widget reads only from there.

## Project structure

```
ObsidianNotes.xcodeproj
├── ObsidianNotes/          menu-bar app
├── ObsidianNotesWidget/    widget extension
│   └── Views/
└── Shared/                 models + indexer (compiled into both targets)
    └── Models/
```
