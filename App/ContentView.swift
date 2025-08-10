import SwiftUI
import OpenEmuInstallerCore

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack {
            HStack {
                Picker("Console", selection: Binding(
                    get: { appState.selectedConsole ?? .unknown },
                    set: { appState.selectedConsole = $0 == .unknown ? nil : $0 }
                )) {
                    Text("All Consoles").tag(Console.unknown)
                    ForEach(Console.allCases.filter { $0 != .unknown }, id: \.self) { c in
                        Text(c.rawValue).tag(c)
                    }
                }
                .pickerStyle(MenuPickerStyle())

                TextField("Search title...", text: $appState.searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())

                Spacer()

                Button(action: { appState.refreshCatalog(force: true) }) {
                    if appState.isRefreshing { ProgressView() } else { Text("Refresh") }
                }
            }
            .padding()

            List(filteredGames) { game in
                GameRow(game: game,
                        status: appState.statuses[game.id] ?? .idle,
                        onInstall: { appState.install(game) })
            }
            .listStyle(.inset)
        }
        .onAppear { if appState.catalog.items.isEmpty { appState.refreshCatalog(force: false) } }
    }

    private var filteredGames: [GameEntry] {
        appState.catalog.items.filter { game in
            let matchesConsole = appState.selectedConsole == nil || appState.selectedConsole == game.console
            let matchesSearch = appState.searchText.isEmpty || game.title.localizedCaseInsensitiveContains(appState.searchText)
            return matchesConsole && matchesSearch
        }
    }
}

struct GameRow: View {
    let game: GameEntry
    let status: InstallStatus
    let onInstall: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(game.title).font(.headline)
                Text(game.console.rawValue).font(.subheadline).foregroundColor(.secondary)
            }
            Spacer()
            Text(statusText)
                .foregroundColor(statusColor)
            Button("Install") { onInstall() }
                .buttonStyle(.borderedProminent)
        }
        .padding(.vertical, 4)
    }

    private var statusText: String {
        switch status {
        case .idle: return "Idle"
        case .downloading: return "Downloading"
        case .extracting: return "Extracting"
        case .installing: return "Installing"
        case .installed: return "Installed"
        case .error: return "Error"
        }
    }

    private var statusColor: Color {
        switch status {
        case .idle: return .secondary
        case .downloading, .extracting, .installing: return .blue
        case .installed: return .green
        case .error: return .red
        }
    }
}

struct PreferencesView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Form {
            Toggle("Launch OpenEmu after install", isOn: Binding(
                get: { appState.prefs.autoLaunchOpenEmu },
                set: { appState.prefs.autoLaunchOpenEmu = $0 }
            ))
        }
        .padding()
        .frame(width: 420)
    }
}
