import Foundation

public protocol CatalogCacheProtocol {
    var cacheURL: URL { get }
    func read() -> Catalog?
    func write(_ catalog: Catalog) throws
}

public final class CatalogCache: CatalogCacheProtocol {
    public let cacheURL: URL

    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(appSupportSubpath: String = "OpenEmuInstaller/catalog.json") {
        let base = FileUtils.applicationSupportDirectory()
        self.cacheURL = base.appendingPathComponent(appSupportSubpath)
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        self.encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if #available(macOS 12.0, *) {
            self.encoder.dateEncodingStrategy = .iso8601
            self.decoder.dateDecodingStrategy = .iso8601
        }
        FileUtils.ensureParentDirectoryExists(for: cacheURL)
    }

    public func read() -> Catalog? {
        guard FileManager.default.fileExists(atPath: cacheURL.path) else { return nil }
        do {
            let data = try Data(contentsOf: cacheURL)
            return try decoder.decode(Catalog.self, from: data)
        } catch {
            return nil
        }
    }

    public func write(_ catalog: Catalog) throws {
        let data = try encoder.encode(catalog)
        try data.write(to: cacheURL, options: .atomic)
    }
}
