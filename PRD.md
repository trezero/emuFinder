Product Requirements Document (PRD)
Project Name: OpenEmu Game Installer (MacOS)
1. Executive Summary
This macOS desktop application allows users to browse a catalog of games sourced from the r/Roms Megathread, download ROMs/ISOs directly into OpenEmu’s Game Library, and automatically launch OpenEmu for immediate play.
The app will run fully locally, with only metadata/ROM fetches hitting the web, and will be optimized for a clean SwiftUI-based interface and secure, structured downloads.

2. Goals & Non-Goals
Goals:

Provide a single, easy-to-use macOS UI to:

Browse available games from the Megathread (console → title → details).

Download ROM/ISO files with correct file structure for OpenEmu.

Show real-time installation status (e.g., Downloading, Installed, Error).

Automatically launch OpenEmu upon successful install.

Work with multiple console types supported by OpenEmu.

Store and cache catalog locally for offline browsing.

Non-Goals:

Hosting or redistributing ROMs (the app will only reference sources from the Megathread).

Modifying OpenEmu’s internal code.

Supporting Windows/Linux (macOS only).

Advanced filtering like region/language unless in catalog data.

3. Primary User Story
As a macOS OpenEmu user, I want to browse a curated list of games from the r/Roms Megathread, click a button to install them, and immediately launch OpenEmu so I can play without manually downloading and importing files.

4. Requirements
4.1 Functional Requirements
Catalog Retrieval

Parse Megathread HTML/Markdown (hosted on GitHub or Reddit Wiki).

Extract: game title, console/system, download link, file type.

Cache parsed results locally (~/Library/Application Support/OpenEmuInstaller/catalog.json).

UI (SwiftUI)

Console filter dropdown.

Search bar (title substring search).

Scrollable list view with:

Game title

Console/system

Status (Idle, Downloading, Installed, Error)

“Install” button per game

Progress indicator during downloads.

Install Workflow

On “Install”:

Download ROM/ISO from source URL.

Validate file extension against OpenEmu-supported types.

If compressed (.zip/.7z), extract to temporary folder.

Copy files into:

javascript
Copy
Edit
~/Library/Application Support/OpenEmu/Game Library/<Console Name>/
Update status to “Installed” or “Error”.

On “Installed”:

Launch OpenEmu via:

bash
Copy
Edit
open -a OpenEmu
Status Tracking

Maintain a persistent installedGames.json mapping (gameID → status).

Reflect status in UI even after app restart.

Auto-Launch

Toggle in preferences: “Launch OpenEmu after install” (default ON).

4.2 Non-Functional Requirements
Performance: Initial catalog fetch/parsing < 5s on broadband.

Storage: Temporary files auto-clean after install.

Security:

HTTPS download only.

No hidden data collection.

Compatibility: macOS 13+ (Ventura or later), Apple Silicon + Intel.

5. Technical Design
5.1 Architecture Overview
Language/Framework: Swift 5, SwiftUI for UI, Combine for state updates.

Data Layer:

HTML parser (SwiftSoup) to scrape Megathread.

URLSession for download tasks with progress tracking.

Business Logic:

InstallManager: handles validation, extraction, and moving to Game Library.

CatalogManager: fetches & parses source data, caches locally.

Persistence: JSON files for catalog and install history.

UI Layer:

CatalogView → List of games.

GameRowView → Displays status, install button, progress.

PreferencesView → Settings.

5.2 Data Flow
Startup → Load cached catalog → Async refresh from Megathread → Update UI.

User clicks Install → InstallManager downloads file → Extracts (if needed) → Moves to Game Library → Updates status → Launch OpenEmu.

5.3 Key Modules
CatalogManager.swift — fetches and parses Megathread HTML into GameEntry objects.

InstallManager.swift — downloads, validates, extracts, moves files, and triggers OpenEmu.

PreferencesManager.swift — stores user settings (e.g., auto-launch).

MainView.swift — SwiftUI list and search UI.

6. Risks & Mitigations
Megathread format changes → Use robust parsing with fallback to cached version.

Download link dead → Show “Unavailable” in UI, allow user to retry later.

File type unsupported by OpenEmu → Pre-check before install.

Large ISOs → Provide progress bar + cancel option.

7. Milestones
Milestone	Deliverable
M1	CatalogManager parses Megathread and displays games in list
M2	InstallManager downloads and moves files into OpenEmu
M3	Install status tracking with persistence
M4	Preferences screen for auto-launch toggle
M5	Full functional test on macOS 13+