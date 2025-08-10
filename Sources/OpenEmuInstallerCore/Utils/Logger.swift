import Foundation

enum Logger {
    static func info(_ msg: String) { print("[INFO] \(msg)") }
    static func warn(_ msg: String) { print("[WARN] \(msg)") }
    static func error(_ msg: String) { fputs("[ERROR] \(msg)\n", stderr) }
}

public enum OpenEmuLauncher {
    @discardableResult
    public static func launch() -> Bool {
        let process = Process()
        process.launchPath = "/usr/bin/open"
        process.arguments = ["-a", "OpenEmu"]
        do {
            try process.run()
            return true
        } catch {
            Logger.error("Failed to launch OpenEmu: \(error)")
            return false
        }
    }
}
