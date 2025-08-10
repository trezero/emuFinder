import SwiftUI
import OpenEmuInstallerCore

@main
struct OpenEmuInstallerApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup("OpenEmu Game Installer") {
            ContentView()
                .environmentObject(appState)
                .frame(minWidth: 900, minHeight: 600)
        }
        Settings {
            PreferencesView()
                .environmentObject(appState)
        }
    }
}
