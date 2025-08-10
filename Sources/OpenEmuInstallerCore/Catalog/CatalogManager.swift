import Foundation

public final class CatalogManager {
    public struct Config {
        public var sourceURL: URL
        public var requestTimeout: TimeInterval
        public var prioritizedConsoles: Set<Console>

        public init(sourceURL: URL = URL(string: "https://r-roms.github.io/?utm_source=chatgpt.com")!,
                    requestTimeout: TimeInterval = 20,
                    prioritizedConsoles: Set<Console> = [.nes, .segaGenesis, .segaMasterSystem, .segaGameGear]) {
            self.sourceURL = sourceURL
            self.requestTimeout = requestTimeout
            self.prioritizedConsoles = prioritizedConsoles
        }
    }

    private let http: HTTPClientProtocol
    private let parser: HTMLParserProtocol
    private let cache: CatalogCacheProtocol
    private let config: Config

    public var cacheURL: URL { cache.cacheURL }

    public init(config: Config = Config(),
                http: HTTPClientProtocol = HTTPClient(),
                parser: HTMLParserProtocol = HTMLParser(),
                cache: CatalogCacheProtocol = CatalogCache()) {
        self.config = config
        self.http = http
        self.parser = parser
        self.cache = cache
    }

    // MARK: - Public API

    public func loadCatalogCached() -> Catalog? {
        return cache.read()
    }

    @discardableResult
    public func refreshCatalog() async throws -> Catalog {
        let (data, _) = try await http.get(config.sourceURL, timeout: config.requestTimeout)
        guard let html = String(data: data, encoding: .utf8) else {
            throw URLError(.cannotDecodeRawData)
        }
        var entries = try parser.parseCatalog(html: html, baseURL: config.sourceURL)

        // Optional: prioritize NES/Sega by sorting to top
        entries.sort { a, b in
            let ap = config.prioritizedConsoles.contains(a.console)
            let bp = config.prioritizedConsoles.contains(b.console)
            if ap != bp { return ap && !bp }
            return a.title.localizedCaseInsensitiveCompare(b.title) == .orderedAscending
        }

        let catalog = Catalog(items: entries)
        try cache.write(catalog)
        return catalog
    }

    public func getCatalog(forceRefresh: Bool = false) async throws -> Catalog {
        if !forceRefresh, let cached = loadCatalogCached() {
            return cached
        }
        do {
            return try await refreshCatalog()
        } catch {
            if let cached = loadCatalogCached() { return cached }
            throw error
        }
    }
}
