import Foundation
import CryptoKit

enum HasherUtil {
    static func stableId(parts: [String]) -> String {
        let joined = parts.joined(separator: "|#|")
        if let data = joined.data(using: .utf8) {
            let digest = Insecure.SHA1.hash(data: data)
            return digest.map { String(format: "%02x", $0) }.joined()
        }
        return UUID().uuidString
    }
}
