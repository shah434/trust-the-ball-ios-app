import SwiftUI

struct SkinPalette {
    let highlight: Color
    let mid: Color
    let deep: Color
    let rim: Color
    let dotGradient: [Color]

    static func palette(for skin: BallSkin) -> SkinPalette {
        switch skin {
        case .obsidian:
            return SkinPalette(
                highlight: Color(hex: 0x3D4049),
                mid: Color(hex: 0x1D1F24),
                deep: Color(hex: 0x050507),
                rim: Color(hex: 0xBFDBFE).opacity(0.24),
                dotGradient: [Color(hex: 0x4B4E59), Color(hex: 0x090A0D)]
            )
        case .bakelite:
            return SkinPalette(
                highlight: Color(hex: 0x4B382A),
                mid: Color(hex: 0x261B13),
                deep: Color(hex: 0x070503),
                rim: Color(hex: 0xFDE6C4).opacity(0.24),
                dotGradient: [Color(hex: 0x735741), Color(hex: 0x160F0A)]
            )
        case .amber:
            return SkinPalette(
                highlight: Color(hex: 0x8C5A18),
                mid: Color(hex: 0x4D2F0A),
                deep: Color(hex: 0x0E0801),
                rim: Color(hex: 0xFDE68A).opacity(0.26),
                dotGradient: [Color(hex: 0xC98629), Color(hex: 0x331E05)]
            )
        case .jade:
            return SkinPalette(
                highlight: Color(hex: 0x286A61),
                mid: Color(hex: 0x123C37),
                deep: Color(hex: 0x030D0C),
                rim: Color(hex: 0xA7F3D0).opacity(0.26),
                dotGradient: [Color(hex: 0x389488), Color(hex: 0x0B2623)]
            )
        case .oxblood:
            return SkinPalette(
                highlight: Color(hex: 0x6B242C),
                mid: Color(hex: 0x3B1116),
                deep: Color(hex: 0x0B0203),
                rim: Color(hex: 0xFECACA).opacity(0.24),
                dotGradient: [Color(hex: 0x96343F), Color(hex: 0x29090D)]
            )
        }
    }
}

enum BrandFont {
    static func wordmark(size: CGFloat = 15) -> Font {
        // Uses bundled JosefinSans-Bold when present; falls back cleanly to system rounded/default bold.
        if UIFont(name: "JosefinSans-Bold", size: size) != nil {
            return .custom("JosefinSans-Bold", size: size)
        }
        return .system(size: size, weight: .bold, design: .default)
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
