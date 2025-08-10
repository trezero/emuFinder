import Foundation

public protocol InstallStatusStoreProtocol {
    func status(for gameId: String) -> InstallStatus
    func setStatus(for gameId: String, status: InstallStatus)
    func all() -> [String: InstallStatus]
}

public final class InstallStatusStore: InstallStatusStoreProtocol {
    private let url: URL
    private var cache: [String: InstallStatus]

    public init(filename: String = "installedGames.json") {
        let dir = FileUtils.applicationSupportDirectory()
        self.url = dir.appendingPathComponent(filename)
        self.cache = [:]
        load()
    }

    public func status(for gameId: String) -> InstallStatus {
        cache[gameId] ?? .idle
    }

    public func setStatus(for gameId: String, status: InstallStatus) {
        cache[gameId] = status
        save()
    }

    public func all() -> [String: InstallStatus] { cache }

    private func load() {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([String: InstallStatus].self, from: data)
            self.cache = decoded
        } catch {
            self.cache = [:]
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(cache)
            try data.write(to: url, options: .atomic)
        } catch {
            // ignore
        }
    }
}
