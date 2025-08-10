import Foundation

public struct GameEntry: Codable, Hashable, Identifiable {
    public let id: String
    public let title: String
    public let console: Console
    public let downloadURL: URL
    public let mirrorURLs: [URL]
    public let fileType: String
    public let notes: String?
    public let sizeBytes: Int64?

    public init(id: String,
                title: String,
                console: Console,
                downloadURL: URL,
                mirrorURLs: [URL] = [],
                fileType: String,
                notes: String? = nil,
                sizeBytes: Int64? = nil) {
        self.id = id
        self.title = title
        self.console = console
        self.downloadURL = downloadURL
        self.mirrorURLs = mirrorURLs
        self.fileType = fileType
        self.notes = notes
        self.sizeBytes = sizeBytes
    }
}
