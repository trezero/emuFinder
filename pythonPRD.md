# Product Requirements Document (PRD)
Project Name: OpenEmu Game Installer (Python + Flask)

1. Executive Summary
A lightweight, local Flask web app for macOS that lets you browse a catalog of games sourced from the r/Roms Megathread (HTML), download ROMs/ISOs, place them into OpenEmu’s Game Library, and optionally launch OpenEmu. It runs entirely on your machine; only metadata and downloads hit the web. Simplicity and reliability are prioritized over advanced features.

2. Goals and Non-Goals
- Goals:
  - Provide a simple local web UI to:
    - Scrape and cache the Megathread into a searchable catalog (console → title → link).
    - Download ROM/ISO files to the correct OpenEmu folder per console.
    - Show basic status: Idle, Downloading, Installed, Error.
    - Optionally launch OpenEmu after install.
  - Work offline using a cached catalog when available.
  - Prioritize Nintendo NES and Sega consoles first, but allow all consoles to work.

- Non-Goals:
  - Hosting or redistributing ROMs.
  - Cloud services, accounts, or analytics.
  - Complex filters (region/language) beyond what exists in the source.
  - Native macOS UI; this is a web app served locally by Flask.

3. Primary User Story
As a macOS OpenEmu user, I want a simple local web app where I can browse games from the Megathread, click Install to place them into OpenEmu’s Game Library, and optionally auto-launch OpenEmu.

4. Requirements
4.1 Functional Requirements
- Catalog Retrieval
  - Source: https://r-roms.github.io/?utm_source=chatgpt.com (HTML).
  - Parse HTML into entries: title, console, primary download URL, file type, optional mirror URLs.
  - Map Megathread headings to internal console names.
  - Cache catalog as JSON: ~/Library/Application Support/OpenEmuInstaller/catalog.json
  - Load cached catalog on startup; refresh on demand.

- Web UI
  - Pages:
    - Catalog: filter by console; search by title substring; list results.
    - Preferences: toggle “Auto-launch OpenEmu after install”.
    - Status: show installed/failed records.
  - Components per row: Title, Console, Status, Install button.
  - Show basic download progress (percent if available; otherwise “Downloading…”).

- Install Workflow
  - On Install:
    - Download via HTTPS (reject non-HTTPS).
    - Validate file extension against basic allowlist (zip, 7z, iso, bin, cue, smc, nes, sfc, n64, gba, etc.).
    - If .zip: extract to a temp directory and move files into the console target folder.
    - If .7z: optional; if `7z` binary exists, extract; otherwise copy as-is and mark “needs manual extraction”.
    - Otherwise: move/copy file directly to the console folder.
  - Destination path:
    - ~/Library/Application Support/OpenEmu/Game Library/<Console Name>/
  - On success: mark status “Installed”.
  - If preferences allow: run open -a OpenEmu to launch.

- Status Tracking
  - Persist installed status: ~/Library/Application Support/OpenEmuInstaller/installedGames.json
  - Record: gameId → status, lastUpdated, filePath(s).

- Preferences
  - Persisted locally in ~/Library/Application Support/OpenEmuInstaller/preferences.json
  - Fields: autoLaunchOpenEmu: bool (default true)

4.2 Non-Functional Requirements
- Simplicity: Minimal dependencies; straightforward code.
- Performance: Initial catalog fetch/parsing < 5s on broadband (best effort).
- Reliability: Fall back to cache if online fetch fails or HTML changes.
- Security:
  - HTTPS-only downloads.
  - No external callbacks or telemetry.
- Compatibility: macOS 13+; Python 3.11+.

5. Technical Design
5.1 Stack
- Backend: Python 3.11+, Flask
- Parsing: requests + BeautifulSoup4
- Templates: Jinja2 + Bootstrap 5 (simple and clean)
- Downloads/Extraction:
  - requests (streaming)
  - zipfile (stdlib) for .zip
  - Optional 7z handling via subprocess("7z") if present; otherwise treat as opaque.
- Persistence:
  - JSON files (catalog.json, installedGames.json, preferences.json)
- Background work:
  - Simple background thread for downloads (concurrent jobs kept small, e.g., 2-3).

5.2 Data Models (JSON)
- Catalog (catalog.json)
  - version: int (start at 1)
  - generatedAt: ISO-8601 string
  - items: [GameEntry]
- GameEntry
  - id: stable SHA1 of console + title + primaryURL
  - title: string
  - console: string (normalized; e.g., “NES”, “Sega Genesis”)
  - downloadURL: string
  - mirrorURLs: [string]
  - fileType: string (lowercase extension)
  - notes: string?
  - sizeBytes: int? (if discoverable)
- InstalledGames (installedGames.json)
  - [gameId: { status: “idle|downloading|installed|error”, updatedAt: ISO-8601, files: [string] }]
- Preferences (preferences.json)
  - { autoLaunchOpenEmu: bool }

5.3 Catalog Parsing Logic
- Fetch the HTML from the Megathread.
- Find console sections by H2/H3 headings; map to known consoles; unknown → ignore initially.
- Within each section, collect links from lists/tables/paragraphs.
- For each anchor:
  - Validate absolute URL and HTTPS.
  - Title: anchor text; if too generic, fall back to file name.
  - fileType: from path extension.
  - Build GameEntry and add to results.
- Deduplicate by id.

5.4 Endpoints (initial)
- GET / → Catalog page (filter/search)
- GET /refresh → Trigger catalog refresh; redirect back to /
- POST /install/<gameId> → Kick off download/extract/install; redirect to /
- GET /status → JSON status payload for polling (optional) or render a status panel
- GET /preferences → Render preferences form
- POST /preferences → Save preferences

5.5 File and Path Conventions
- Base app support dir: ~/Library/Application Support/OpenEmuInstaller/
  - catalog.json
  - installedGames.json
  - preferences.json
  - temp/ (for downloads and extraction)
- OpenEmu library base:
  - ~/Library/Application Support/OpenEmu/Game Library/<Console Name>/

5.6 UI/UX
- Catalog page:
  - Top bar: Console dropdown (All + key consoles), search field, Refresh button.
  - Table/List: Title | Console | Status | Install button
  - Progress indicator: “Downloading… (34%)” if content-length available; else just “Downloading…”.
- Preferences page:
  - Toggle: Auto-launch OpenEmu after successful install
  - Save button

6. Risks and Mitigations
- Megathread HTML changes:
  - Mitigation: tolerant parsing with multiple selectors; cache fallback.
- Dead links:
  - Mark as “Unavailable”; keep retry option.
- Unsupported formats (e.g., 7z):
  - Copy as-is or require user to install `7z`; clearly indicate “needs manual extraction”.
- Large files and timeouts:
  - Stream downloads; show progress; allow retry.

7. Milestones
- M1: Catalog scraper and cache (CLI-only) working
- M2: Flask app scaffold with catalog page, filter, search; refresh and preferences
- M3: Install workflow for ZIP + direct ROM files (copy/move); status tracking
- M4: Optional 7z support if `7z` exists; basic progress reporting
- M5: Polish UI, error handling, docs; full functional test on macOS 13+

8. Setup and Run (for documentation)
- Requirements: Python 3.11+, pip, macOS 13+, OpenEmu installed
- Create venv and install:
  - pip install flask requests beautifulsoup4
  - optional: py7zr if we choose a Python lib for 7z; or rely on `7z` binary
- Run:
  - export FLASK_APP=app.main:create_app
  - flask run (or python -m flask run)
- Open browser at http://127.0.0.1:5000

9. Success Criteria
- User can browse catalog in a local web UI.
- Installing a NES or Sega title places files into the correct OpenEmu folder.
- Installed status persists across restarts.
- Optional auto-launch of OpenEmu works.

10. Future Enhancements (Out of scope now)
- Advanced metadata (region/language) if exposed in Megathread.
- Concurrency controls and a small job queue.
- Download cancellation.
- OS notifications on completion.

This PRD prioritizes a minimal, reliable Python/Flask solution with a simple UI and local-only operation, adhering to the original intent without the complexity of a native macOS app.
