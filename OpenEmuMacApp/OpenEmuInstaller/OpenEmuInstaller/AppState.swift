import Foundation
import Combine
import OpenEmuInstallerCore

final class AppState: ObservableObject {
    @Published var catalog: Catalog = Catalog(items: [])
    @Published var searchText: String = ""
    @Published var selectedConsole: Console? = nil
    @Published var statuses: [String: InstallStatus] = [:]
    @Published var isRefreshing = false

    let catalogManager: CatalogManager
    let installManager: InstallManager
    let prefs: PreferencesManager
    private let statusStore: InstallStatusStore

    private var cancellables = Set<AnyCancellable>()

    init() {
        self.catalogManager = CatalogManager()
        self.statusStore = InstallStatusStore()
        self.installManager = InstallManager(statusStore: statusStore)
        self.prefs = PreferencesManager()
        self.statuses = statusStore.all()
    }

    func refreshCatalog(force: Bool) {
        isRefreshing = true
        Task { @MainActor in
            do {
                let cat = try await catalogManager.getCatalog(forceRefresh: force)
                self.catalog = cat
            } catch {
                print("Catalog refresh error: \(error)")
            }
            self.isRefreshing = false
        }
    }

    func install(_ game: GameEntry) {
        installManager.onProgress { [weak self] prog in
            DispatchQueue.main.async {
                self?.statuses[game.id] = .downloading
            }
        }
        Task { @MainActor in
            do {
                try await installManager.install(game: game, autoLaunch: prefs.autoLaunchOpenEmu)
                self.statuses[game.id] = .installed
            } catch {
                self.statuses[game.id] = .error
            }
        }
    }
}
