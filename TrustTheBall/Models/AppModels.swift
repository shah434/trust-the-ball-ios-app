import Foundation

enum AppMode: String, CaseIterable, Identifiable {
    case classic
    case feelingLucky

    var id: String { rawValue }
    var title: String {
        switch self {
        case .classic: return "Classic"
        case .feelingLucky: return "Feeling Lucky"
        }
    }
}

enum VerdictPolarity: String, Codable {
    case yes
    case no
    case maybe
}

struct Verdict: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let text: String
    let polarity: VerdictPolarity
}

enum PromptCategory: String, Codable, CaseIterable, Identifiable {
    case nightOut
    case lifeFood
    case culture

    var id: String { rawValue }

    var label: String {
        switch self {
        case .nightOut: return "NIGHT OUT"
        case .lifeFood: return "LIFE / FOOD"
        case .culture: return "CULTURE"
        }
    }

    var menuTitle: String {
        switch self {
        case .nightOut: return "Night Out & Dates"
        case .lifeFood: return "Life & Food"
        case .culture: return "Culture & Moments"
        }
    }
}

struct PromptItem: Identifiable, Codable, Equatable {
    let id: String
    let category: PromptCategory
    let question: String
    let verdicts: [Verdict]
}

enum ThemeMode: String, CaseIterable, Identifiable {
    case system
    case auto
    case day
    case night

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .auto: return "Auto (7pm–7am)"
        case .day: return "Day"
        case .night: return "Night"
        }
    }

    func resolvedIsNight(systemIsDark: Bool = false, date: Date = .now) -> Bool {
        switch self {
        case .system: return systemIsDark
        case .night: return true
        case .day: return false
        case .auto:
            let hour = Calendar.current.component(.hour, from: date)
            return hour >= 19 || hour < 7
        }
    }
}

enum BallSkin: String, CaseIterable, Identifiable {
    case obsidian
    case bakelite
    case amber
    case jade
    case oxblood
    case pearl

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .obsidian: return "Prussian Slate"
        case .bakelite: return "Bakelite"
        case .amber: return "Amber"
        case .jade: return "Jade"
        case .oxblood: return "Oxblood"
        case .pearl: return "Pearl"
        }
    }
}

enum SeasonLayer: String, CaseIterable, Identifiable {
    case snow
    case leaves
    case rain
    case off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .snow: return "Snow"
        case .leaves: return "Leaves"
        case .rain: return "Rain"
        case .off: return "Off"
        }
    }
}

enum RollAnimationStyle: CaseIterable {
    case pendulumSlosh
    case deepSubmerge
    case mechanicalDetent

    var duration: Double {
        switch self {
        case .pendulumSlosh: return 0.38
        case .deepSubmerge: return 0.42
        case .mechanicalDetent: return 0.32
        }
    }
}
