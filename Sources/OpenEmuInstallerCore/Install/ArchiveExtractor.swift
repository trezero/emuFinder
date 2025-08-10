import Foundation
import ZIPFoundation

public protocol ArchiveExtractorProtocol {
    func extractZip(archiveURL: URL, to destination: URL) throws
}

public final class ArchiveExtractor: ArchiveExtractorProtocol {
    public init() {}

    public func extractZip(archiveURL: URL, to destination: URL) throws {
        let archive = try Archive(url: archiveURL, accessMode: .read)
        try archive.extractAll(to: destination)
    }
}

private extension Archive {
    func extractAll(to destination: URL) throws {
        let fm = FileManager.default
        for entry in self {
            let outURL = destination.appendingPathComponent(entry.path)
            let dirURL = outURL.deletingLastPathComponent()
            if !fm.fileExists(atPath: dirURL.path) {
                try fm.createDirectory(at: dirURL, withIntermediateDirectories: true)
            }
            _ = try self.extract(entry, to: outURL)
        }
    }
}
