import Foundation

public enum InstallStatus: String, Codable {
    case idle
    case downloading
    case extracting
    case installing
    case installed
    case error
}

public struct InstallProgress: Sendable {
    public let bytesWritten: Int64
    public let totalBytesExpected: Int64
    public var fractionCompleted: Double {
        guard totalBytesExpected > 0 else { return 0 }
        return Double(bytesWritten) / Double(totalBytesExpected)
    }
}

public protocol InstallManagerProtocol {
    func install(game: GameEntry, autoLaunch: Bool) async throws
}

public final class InstallManager: NSObject, InstallManagerProtocol, URLSessionDownloadDelegate {
    private let statusStore: InstallStatusStoreProtocol
    private let extractor: ArchiveExtractorProtocol

    private var progressHandler: ((InstallProgress) -> Void)?

    public init(statusStore: InstallStatusStoreProtocol = InstallStatusStore(),
                extractor: ArchiveExtractorProtocol = ArchiveExtractor()) {
        self.statusStore = statusStore
        self.extractor = extractor
    }

    public func onProgress(_ handler: @escaping (InstallProgress) -> Void) {
        self.progressHandler = handler
    }

    public func install(game: GameEntry, autoLaunch: Bool) async throws {
        statusStore.setStatus(for: game.id, status: .downloading)

        // Create download session
        let config = URLSessionConfiguration.default
        let session = URLSession(configuration: config, delegate: self, delegateQueue: nil)

        let (tempURL, response) = try await session.download(from: game.downloadURL)
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else {
            statusStore.setStatus(for: game.id, status: .error)
            throw URLError(.badServerResponse)
        }

        statusStore.setStatus(for: game.id, status: .installing)

        let fileExt = game.fileType.lowercased()
        let fm = FileManager.default

        // Prepare destination directory
        let destDir = InstallManager.consoleLibraryPath(for: game.console)
        FileUtils.ensureDirectoryExists(destDir)

        var finalFiles: [URL] = []

        if fileExt == "zip" {
            statusStore.setStatus(for: game.id, status: .extracting)
            let tempExtractDir = FileManager.default.temporaryDirectory.appendingPathComponent("emu_extract_\(UUID().uuidString)", isDirectory: true)
            FileUtils.ensureDirectoryExists(tempExtractDir)
            try extractor.extractZip(archiveURL: tempURL, to: tempExtractDir)
            // Move extracted files into destDir
            if let enumerator = fm.enumerator(at: tempExtractDir, includingPropertiesForKeys: nil) {
                let items = Array(enumerator)
                for case let fileURL as URL in items {
                    guard fm.fileExists(atPath: fileURL.path) else { continue }
                    if fileURL.hasDirectoryPath { continue }
                    let target = destDir.appendingPathComponent(fileURL.lastPathComponent)
                    if fm.fileExists(atPath: target.path) {
                        try? fm.removeItem(at: target)
                    }
                    try fm.moveItem(at: fileURL, to: target)
                    finalFiles.append(target)
                }
            }
            try? fm.removeItem(at: tempExtractDir)
        } else {
            // Direct move/copy into dest
            let target = destDir.appendingPathComponent(game.downloadURL.lastPathComponent)
            if fm.fileExists(atPath: target.path) {
                try? fm.removeItem(at: target)
            }
            try fm.moveItem(at: tempURL, to: target)
            finalFiles = [target]
        }

        statusStore.setStatus(for: game.id, status: .installed)

        if autoLaunch {
            OpenEmuLauncher.launch()
        }
    }

    // MARK: URLSessionDownloadDelegate
    public func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        // No-op: we use async 'download(from:)' which returns the temp URL directly.
    }
    public func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        progressHandler?(InstallProgress(bytesWritten: totalBytesWritten, totalBytesExpected: totalBytesExpectedToWrite))
    }

    // MARK: Helpers
    public static func consoleLibraryPath(for console: Console) -> URL {
        let base = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/OpenEmu/Game Library", isDirectory: true)
        return base.appendingPathComponent(console.rawValue, isDirectory: true)
    }
}
