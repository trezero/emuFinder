# emuFinder
# OpenEmu Game Installer (macOS)

A native SwiftUI app to browse a catalog of games from the r/Roms Megathread and install ROMs/ISOs directly into OpenEmu’s Game Library. Fully local execution; only metadata and downloads hit the web.

## Features

- Browse catalog parsed from Megathread (https://r-roms.github.io).
- Console filter and title search.
- One-click Install to the correct OpenEmu Game Library folder.
- Auto-launch OpenEmu after install (toggle in Preferences).
- Persistent install statuses across app restarts.
- Local catalog caching for fast startup and offline viewing.

## Requirements

- macOS 13+ (Ventura or later)
- Xcode 15+ or Swift 5.9 toolchain
- OpenEmu installed (https://openemu.org/)

## Project Structure

- `Package.swift` — Swift Package Manager manifest
- `Sources/OpenEmuInstallerCore/` — Core library
  - `Models/` — `GameEntry`, `Console`, `Catalog`
  - `Networking/` — `HTTPClient`
  - `Parsing/` — `HTMLParser` (SwiftSoup)
  - `Catalog/` — `CatalogManager`, `CatalogCache`
  - `Install/` — `InstallManager`, `ArchiveExtractor`, `InstallStatusStore`
  - `Preferences/` — `PreferencesManager`
  - `Utils/` — `FileUtils`, `HasherUtil`, `Logger`, `OpenEmuLauncher`
- `App/` — SwiftUI executable target
  - `OpenEmuInstallerApp.swift` — App entry
  - `AppState.swift` — Shared app state using Combine
  - `ContentView.swift` — Main list, game rows, Preferences view
- `Tests/` — Unit tests (placeholder)

## Architecture & Data Flow

- Startup: load cached catalog → async refresh from Megathread → update UI.
- Install click: download → (optional) extract → move files into OpenEmu Game Library → update status → optionally launch OpenEmu.
- Persistence:
  - Catalog cache: `~/Library/Application Support/OpenEmuInstaller/catalog.json`
  - Install status: `~/Library/Application Support/OpenEmuInstaller/installedGames.json`

## Build & Run

1. Open in Xcode: File → Open… → select the project folder.
2. Choose the scheme `OpenEmuInstallerApp` and run.

Or using CLI:

```bash
swift build
swift run OpenEmuInstallerApp
```

Note: the first build fetches dependencies (`SwiftSoup`, `ZIPFoundation`).

## Usage

- Use the Console picker and Search field to filter.
- Click Install to download and place ROMs in:
  `~/Library/Application Support/OpenEmu/Game Library/<Console Name>/`
- Toggle auto-launch of OpenEmu in Settings.

## Catalog Parsing

- Source: `https://r-roms.github.io/?utm_source=chatgpt.com` (HTML).
- Parser walks H2/H3 headings for console sections and collects links from lists, tables, and paragraphs.
- Stable IDs are generated per entry via SHA1 over console + title + URL.
- Consoles prioritized in UI sorting: NES and Sega family.

## Supported File Types

- ZIP archives are extracted using ZIPFoundation.
- Other extensions are currently copied as-is. 7z is not extracted by default; if you require 7z support, consider installing `7z` and extend `ArchiveExtractor` accordingly.

## Security & Legal Notes

- HTTPS downloads only (enforced by source). No ROMs are hosted or redistributed by this app.
- The app does not collect analytics or personal data.
- Ensure you own the rights to any games you download.

## Troubleshooting

- Empty catalog: the Megathread format may have changed. The app falls back to cached data if available. Try Refresh.
- Install failed: verify disk space and that OpenEmu is installed. Check console logs for details.
- Permissions: if moving files fails, ensure the app has permission to write to `~/Library/Application Support/OpenEmu/Game Library/`.

## Extending

- Add console aliases in `Console.from(heading:)`.
- Implement richer table parsing in `HTMLParser` for metadata columns.
- Add extraction for 7z (e.g., by invoking `/usr/local/bin/7z`).
- Expand UI with progress per download and cancel support.

## License

This project is provided as-is for educational purposes.
