import Foundation

public enum Console: String, Codable, CaseIterable, Hashable {
    // Prioritized
    case nes = "NES"
    case segaGenesis = "Sega Genesis"
    case segaMasterSystem = "Sega Master System"
    case segaGameGear = "Sega Game Gear"

    // Common additional consoles (extend over time)
    case snes = "SNES"
    case n64 = "Nintendo 64"
    case gba = "Game Boy Advance"
    case gbc = "Game Boy Color"
    case gb = "Game Boy"
    case nds = "Nintendo DS"
    case gameCube = "Nintendo GameCube"
    case wii = "Nintendo Wii"
    case psx = "PlayStation"
    case psp = "PSP"
    case saturn = "Sega Saturn"
    case dreamcast = "Sega Dreamcast"
    case unknown = "Unknown"
}

public extension Console {
    static func from(heading: String) -> Console {
        let h = heading.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        // NES
        if h.contains("nes") && !h.contains("snes") { return .nes }
        // Sega
        if h.contains("genesis") || h.contains("mega drive") { return .segaGenesis }
        if h.contains("master system") { return .segaMasterSystem }
        if h.contains("game gear") { return .segaGameGear }
        // Nintendo
        if h.contains("snes") || h.contains("super nintendo") { return .snes }
        if h.contains("n64") || h.contains("nintendo 64") { return .n64 }
        if h.contains("gba") || h.contains("game boy advance") { return .gba }
        if h.contains("gbc") || h.contains("game boy color") { return .gbc }
        if h.contains("gb ") || h == "gb" || h.contains("game boy") { return .gb }
        if h.contains("nds") || h.contains("nintendo ds") { return .nds }
        if h.contains("gamecube") { return .gameCube }
        if h.contains("wii") { return .wii }
        // Sony
        if h.contains("psx") || h.contains("playstation") { return .psx }
        if h.contains("psp") { return .psp }
        // Sega others
        if h.contains("saturn") { return .saturn }
        if h.contains("dreamcast") { return .dreamcast }
        return .unknown
    }
}
