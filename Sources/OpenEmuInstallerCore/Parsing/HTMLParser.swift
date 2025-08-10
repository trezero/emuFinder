import Foundation
import SwiftSoup

public protocol HTMLParserProtocol {
    func parseCatalog(html: String, baseURL: URL) throws -> [GameEntry]
}

public final class HTMLParser: HTMLParserProtocol {
    public init() {}

    public func parseCatalog(html: String, baseURL: URL) throws -> [GameEntry] {
        let doc = try SwiftSoup.parse(html, baseURL.absoluteString)
        var results: [GameEntry] = []

        // Strategy: iterate over headings (h2/h3) to find console sections
        let headings = try doc.select("h2, h3")
        for heading in headings.array() {
            let headingText = try heading.text()
            let console = Console.from(heading: headingText)
            if console == .unknown { continue }

            // Gather sibling elements until next heading of same or higher level
            var cursor: Element? = try? heading.nextElementSibling()
            while let el = cursor {
                let tag = el.tagName().lowercased()
                if tag == "h2" || tag == "h3" { break }

                // Common structures: lists of links or tables
                // 1) Lists
                let listLinks = try el.select("li a[href]")
                if listLinks.isEmpty() == false {
                    for a in listLinks.array() {
                        try appendEntry(from: a, console: console, into: &results)
                    }
                }

                // 2) Tables (anchor tags inside)
                let tableLinks = try el.select("table a[href]")
                if tableLinks.isEmpty() == false {
                    for a in tableLinks.array() {
                        try appendEntry(from: a, console: console, into: &results)
                    }
                }

                // 3) Paragraph links
                let paraLinks = try el.select("p a[href]")
                if paraLinks.isEmpty() == false {
                    for a in paraLinks.array() {
                        try appendEntry(from: a, console: console, into: &results)
                    }
                }

                cursor = try? el.nextElementSibling()
            }
        }

        // De-duplicate by id
        var seen = Set<String>()
        results = results.filter { entry in
            if seen.contains(entry.id) { return false }
            seen.insert(entry.id)
            return true
        }

        return results
    }

    private func appendEntry(from anchor: Element, console: Console, into results: inout [GameEntry]) throws {
        guard let href = try? anchor.attr("href"),
              let url = URL(string: href),
              url.scheme?.hasPrefix("http") == true else { return }

        let titleText = try anchor.text().trimmingCharacters(in: .whitespacesAndNewlines)
        if titleText.isEmpty { return }

        let fileType = url.pathExtension.lowercased()
        let id = HasherUtil.stableId(parts: [console.rawValue, titleText, url.absoluteString])

        let entry = GameEntry(
            id: id,
            title: titleText,
            console: console,
            downloadURL: url,
            mirrorURLs: [],
            fileType: fileType,
            notes: nil,
            sizeBytes: nil
        )
        results.append(entry)
    }
}
