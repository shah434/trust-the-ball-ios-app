import SwiftUI

struct SkinPalette {
    let highlight: Color
    let mid: Color
    let deep: Color
    let rim: Color
    let ambientColor: Color
    let trimColor: Color
    let nightTextAccent: Color
    let dayTextAccent: Color
    let dotGradient: [Color]

    func textAccent(isNight: Bool) -> Color {
        isNight ? nightTextAccent : dayTextAccent
    }

    static func palette(for skin: BallSkin) -> SkinPalette {
        switch skin {
        case .obsidian:
            return SkinPalette(
                highlight: Color(hex: 0x354D6B),
                mid: Color(hex: 0x1B2B40),
                deep: Color(hex: 0x0D1624),
                rim: Color(hex: 0xBFDBFE).opacity(0.30),
                ambientColor: Color(hex: 0x3B5B82),
                trimColor: Color(hex: 0xBAE6FD), // Ice Blue
                nightTextAccent: Color(hex: 0xBAE6FD),
                dayTextAccent: Color(hex: 0x2A4566),
                dotGradient: [Color(hex: 0x426085), Color(hex: 0x0D1624)]
            )
        case .bakelite:
            return SkinPalette(
                highlight: Color(hex: 0x564131),
                mid: Color(hex: 0x302218),
                deep: Color(hex: 0x17100B),
                rim: Color(hex: 0xFDE6C4).opacity(0.28),
                ambientColor: Color(hex: 0x9C6B3B),
                trimColor: Color(hex: 0xE6C280), // Warm Bronze
                nightTextAccent: Color(hex: 0xE6C280),
                dayTextAccent: Color(hex: 0x6E4D32),
                dotGradient: [Color(hex: 0x735741), Color(hex: 0x160F0A)]
            )
        case .amber:
            return SkinPalette(
                highlight: Color(hex: 0x9E671E),
                mid: Color(hex: 0x5C380D),
                deep: Color(hex: 0x241504),
                rim: Color(hex: 0xFDE68A).opacity(0.30),
                ambientColor: Color(hex: 0xD97706),
                trimColor: Color(hex: 0xE6C280), // Warm Bronze
                nightTextAccent: Color(hex: 0xE6C280),
                dayTextAccent: Color(hex: 0x925711),
                dotGradient: [Color(hex: 0xC98629), Color(hex: 0x331E05)]
            )
        case .jade:
            return SkinPalette(
                highlight: Color(hex: 0x2F7B70),
                mid: Color(hex: 0x174A44),
                deep: Color(hex: 0x0A2421),
                rim: Color(hex: 0xA7F3D0).opacity(0.30),
                ambientColor: Color(hex: 0x2DD4BF),
                trimColor: Color(hex: 0xA7F3D0), // Seafoam Mint
                nightTextAccent: Color(hex: 0xA7F3D0),
                dayTextAccent: Color(hex: 0x166156),
                dotGradient: [Color(hex: 0x389488), Color(hex: 0x0B2623)]
            )
        case .oxblood:
            return SkinPalette(
                highlight: Color(hex: 0x7A2A33),
                mid: Color(hex: 0x47151B),
                deep: Color(hex: 0x1E080B),
                rim: Color(hex: 0xFECACA).opacity(0.28),
                ambientColor: Color(hex: 0xE11D48),
                trimColor: Color(hex: 0xF9C4B8), // Rose Gold
                nightTextAccent: Color(hex: 0xF9C4B8),
                dayTextAccent: Color(hex: 0x9F2D3A),
                dotGradient: [Color(hex: 0x96343F), Color(hex: 0x29090D)]
            )
        case .pearl:
            return SkinPalette(
                highlight: Color(hex: 0xFFFFFF),
                mid: Color(hex: 0xF2EFE9),
                deep: Color(hex: 0xBEB7AC),
                rim: Color(hex: 0xFFFFFF).opacity(0.78),
                ambientColor: Color(hex: 0xCBD5E1),
                trimColor: Color(hex: 0xCBD5E1), // Platinum
                nightTextAccent: Color(hex: 0xBAE6FD), // Prussian Slate Ice Blue
                dayTextAccent: Color(hex: 0x2A4566),   // Prussian Slate Deep Blue
                dotGradient: [Color(hex: 0xFFFFFF), Color(hex: 0xB8B1A6)]
            )
        }
    }
}

enum BrandFont {
    private static let didRegister: Bool = {
        if let url = Bundle.main.url(forResource: "JosefinSans-Bold", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        return true
    }()

    static func wordmark(size: CGFloat = 18) -> Font {
        _ = didRegister
        let candidates = ["JosefinSans-Bold", "Josefin Sans Bold"] + UIFont.fontNames(forFamilyName: "Josefin Sans")
        for name in candidates where UIFont(name: name, size: size) != nil {
            return .custom(name, size: size, relativeTo: .headline)
        }
        if UIFont(name: "AvenirNext-Bold", size: size) != nil {
            return .custom("AvenirNext-Bold", size: size, relativeTo: .headline)
        }
        return .system(size: size, weight: .bold, design: .rounded)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
