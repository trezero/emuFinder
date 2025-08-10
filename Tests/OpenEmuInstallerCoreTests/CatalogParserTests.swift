import XCTest
@testable import OpenEmuInstallerCore

final class CatalogParserTests: XCTestCase {
    func testConsoleMappingBasics() throws {
        XCTAssertEqual(Console.from(heading: "NES"), .nes)
        XCTAssertEqual(Console.from(heading: "Sega Genesis"), .segaGenesis)
        XCTAssertEqual(Console.from(heading: "SNES"), .snes)
        XCTAssertEqual(Console.from(heading: "Nintendo 64"), .n64)
    }

    func testHasherStableId() {
        let a = HasherUtil.stableId(parts: ["NES", "Super Mario Bros", "https://example.com/a.zip"])
        let b = HasherUtil.stableId(parts: ["NES", "Super Mario Bros", "https://example.com/a.zip"])
        XCTAssertEqual(a, b)
    }
}
