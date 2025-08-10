import Foundation

public protocol HTTPClientProtocol {
    func get(_ url: URL, timeout: TimeInterval) async throws -> (data: Data, mimeType: String?)
}

public final class HTTPClient: HTTPClientProtocol {
    public init() {}

    public func get(_ url: URL, timeout: TimeInterval = 20) async throws -> (data: Data, mimeType: String?) {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = timeout
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15", forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")

        let maxRetries = 2
        var lastError: Error?
        for attempt in 0...maxRetries {
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                let http = response as? HTTPURLResponse
                guard let status = http?.statusCode, 200..<300 ~= status else {
                    throw URLError(.badServerResponse)
                }
                let mime = http?.value(forHTTPHeaderField: "Content-Type")
                return (data, mime)
            } catch {
                lastError = error
                if attempt < maxRetries {
                    try? await Task.sleep(nanoseconds: UInt64(300_000_000) * UInt64(attempt + 1))
                    continue
                }
            }
        }
        throw lastError ?? URLError(.cannotLoadFromNetwork)
    }
}
