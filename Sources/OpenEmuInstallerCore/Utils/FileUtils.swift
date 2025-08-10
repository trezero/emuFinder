import Foundation

enum FileUtils {
    static func applicationSupportDirectory() -> URL {
        let fm = FileManager.default
        if let url = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let appDir = url.appendingPathComponent("OpenEmuInstaller", isDirectory: true)
            ensureDirectoryExists(appDir)
            return appDir
        }
        // Fallback to home directory
        let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
        let appDir = home.appendingPathComponent("Library/Application Support/OpenEmuInstaller", isDirectory: true)
        ensureDirectoryExists(appDir)
        return appDir
    }

    static func ensureDirectoryExists(_ url: URL) {
        let fm = FileManager.default
        if !fm.fileExists(atPath: url.path) {
            try? fm.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }

    static func ensureParentDirectoryExists(for fileURL: URL) {
        ensureDirectoryExists(fileURL.deletingLastPathComponent())
    }
}
