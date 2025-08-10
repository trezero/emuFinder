import Foundation

public struct Catalog: Codable, Hashable {
    public let version: Int
    public let generatedAt: Date
    public let items: [GameEntry]

    public init(version: Int = 1, generatedAt: Date = Date(), items: [GameEntry]) {
        self.version = version
        self.generatedAt = generatedAt
        self.items = items
    }
}
