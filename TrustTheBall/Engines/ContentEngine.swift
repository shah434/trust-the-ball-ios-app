import Foundation

@MainActor
final class ContentEngine {
    let anytimeVerdicts: [Verdict]
    private(set) var prompts: [PromptItem]

    private var verdictBag: [Verdict] = []
    private var lastVerdictText: String?
    private var recentPromptIDs: [String] = []
    private var consecutiveSkips: Int = 0
    private var lastCategory: PromptCategory?
    private var sameCategoryStreak: Int = 0

    // 2-bucket preference weights: weekday daytime vs. evenings & weekends
    private var weightsDay: [PromptCategory: Double]
    private var weightsNight: [PromptCategory: Double]

    private let dayWeightsKey = "gc_weights_day"
    private let nightWeightsKey = "gc_weights_night"
    private let recentKey = "gc_recent_prompts"

    init(bundle: Bundle = .main) {
        self.anytimeVerdicts = Self.loadJSON(filename: "anytime_verdicts", from: bundle) ?? [
            Verdict(id: "f1", text: "HARD YES.", polarity: .yes),
            Verdict(id: "f2", text: "SKIP IT.", polarity: .no),
            Verdict(id: "f3", text: "COUNT ON IT.", polarity: .yes),
            Verdict(id: "f4", text: "NOT TONIGHT.", polarity: .no),
            Verdict(id: "f5", text: "SLEEP ON IT.", polarity: .maybe)
        ]
        self.prompts = [
            PromptItem(
                id: "fp1",
                category: .nightOut,
                question: "Should we go to the next spot?",
                verdicts: [
                    Verdict(id: "fp1y", text: "ONE MORE SPOT.", polarity: .yes),
                    Verdict(id: "fp1n", text: "CALL IT. GRAB FRIES.", polarity: .no)
                ]
            )
        ]
        self.weightsDay = Self.loadWeights(forKey: dayWeightsKey)
        self.weightsNight = Self.loadWeights(forKey: nightWeightsKey)
        self.recentPromptIDs = UserDefaults.standard.stringArray(forKey: recentKey) ?? []
    }

    func loadPromptsInBackgroundIfNeeded(from bundle: Bundle = .main) async {
        guard prompts.count <= 1 else { return }
        let loaded: [PromptItem]? = await Task.detached(priority: .userInitiated) {
            Self.loadJSON(filename: "prompts", from: bundle)
        }.value
        if let loaded, !loaded.isEmpty {
            self.prompts = loaded
        }
    }

    func drawAnytimeVerdict(binaryOnly: Bool) -> Verdict {
        let pool = binaryOnly ? anytimeVerdicts.filter { $0.polarity != .maybe } : anytimeVerdicts
        guard !pool.isEmpty else { return Verdict(id: "def", text: "GO FOR IT.", polarity: .yes) }

        if verdictBag.isEmpty || (binaryOnly && verdictBag.allSatisfy { $0.polarity == .maybe }) {
            verdictBag = shuffledBag(from: pool)
        }

        var next = verdictBag.removeFirst()
        if binaryOnly && next.polarity == .maybe {
            verdictBag = shuffledBag(from: pool)
            next = verdictBag.removeFirst()
        }
        lastVerdictText = next.text
        return next
    }

    func drawPromptVerdict(for prompt: PromptItem) -> Verdict {
        guard !prompt.verdicts.isEmpty else { return drawAnytimeVerdict(binaryOnly: true) }
        let choices = prompt.verdicts.filter { $0.text != lastVerdictText }
        let pool = choices.isEmpty ? prompt.verdicts : choices
        let next = pool[Int.random(in: 0..<pool.count)]
        lastVerdictText = next.text
        return next
    }

    func nextPrompt(filter: PromptCategory?) -> PromptItem {
        let filtered = filter.map { cat in prompts.filter { $0.category == cat } } ?? prompts
        let pool = filtered.isEmpty ? prompts : filtered

        // Freshness: avoid last ~10 seen prompts when possible
        let unseen = pool.filter { !recentPromptIDs.contains($0.id) }
        var candidates = unseen.isEmpty ? pool : unseen

        // Circuit breaker: force category change after 2 consecutive skips or streak of 2
        if filter == nil, let lastCat = lastCategory, (consecutiveSkips >= 2 || sameCategoryStreak >= 2) {
            let switched = candidates.filter { $0.category != lastCat }
            if !switched.isEmpty { candidates = switched }
        }

        let bucket = isWeekdayDaytime() ? weightsDay : weightsNight
        let chosen = weightedPick(from: candidates, weights: bucket)

        if chosen.category == lastCategory {
            sameCategoryStreak += 1
        } else {
            lastCategory = chosen.category
            sameCategoryStreak = 1
        }

        recentPromptIDs.append(chosen.id)
        if recentPromptIDs.count > 10 {
            recentPromptIDs.removeFirst(recentPromptIDs.count - 10)
        }
        UserDefaults.standard.set(recentPromptIDs, forKey: recentKey)
        return chosen
    }

    func recordPromptRoll(category: PromptCategory, isSeriesOrShare: Bool) {
        consecutiveSkips = 0
        adjustWeight(category: category, factor: isSeriesOrShare ? 1.50 : 1.25)
    }

    func recordPromptSkip(category: PromptCategory, quickFlip: Bool) {
        consecutiveSkips += 1
        adjustWeight(category: category, factor: quickFlip ? 0.96 : 0.85)
    }

    func resetTaste() {
        weightsDay = Self.defaultWeights()
        weightsNight = Self.defaultWeights()
        recentPromptIDs = []
        consecutiveSkips = 0
        sameCategoryStreak = 0
        saveWeights()
        UserDefaults.standard.removeObject(forKey: recentKey)
    }

    func topCategoryLabel() -> String {
        let bucket = isWeekdayDaytime() ? weightsDay : weightsNight
        let best = bucket.max { $0.value < $1.value }?.key ?? .nightOut
        return best.menuTitle.replacingOccurrences(of: " & Dates", with: "").replacingOccurrences(of: " & Moments", with: "")
    }

    private func shuffledBag(from pool: [Verdict]) -> [Verdict] {
        var arr = pool
        // Fisher-Yates using SystemRandomNumberGenerator
        for i in stride(from: arr.count - 1, through: 1, by: -1) {
            let j = Int.random(in: 0...i)
            arr.swapAt(i, j)
        }
        if arr.count > 1 && arr[0].text == lastVerdictText {
            let swapIndex = Int.random(in: 1..<arr.count)
            arr.swapAt(0, swapIndex)
        }
        return arr
    }

    private func weightedPick(from items: [PromptItem], weights: [PromptCategory: Double]) -> PromptItem {
        let totals = items.map { max(0.3, weights[$0.category] ?? 1.0) }
        let sum = totals.reduce(0, +)
        var target = Double.random(in: 0..<sum)
        for (item, w) in zip(items, totals) {
            target -= w
            if target <= 0 { return item }
        }
        return items[0]
    }

    private func adjustWeight(category: PromptCategory, factor: Double) {
        let decay = 0.95
        if isWeekdayDaytime() {
            for cat in PromptCategory.allCases {
                let base = (weightsDay[cat] ?? 1.0) * decay
                weightsDay[cat] = min(2.0, max(0.3, cat == category ? base * factor : base))
            }
        } else {
            for cat in PromptCategory.allCases {
                let base = (weightsNight[cat] ?? 1.0) * decay
                weightsNight[cat] = min(2.0, max(0.3, cat == category ? base * factor : base))
            }
        }
        saveWeights()
    }

    private func isWeekdayDaytime(date: Date = .now) -> Bool {
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: date) // 1 Sun ... 7 Sat
        let hour = cal.component(.hour, from: date)
        return (2...6).contains(weekday) && (6..<18).contains(hour)
    }

    private func saveWeights() {
        UserDefaults.standard.set(Dictionary(uniqueKeysWithValues: weightsDay.map { ($0.key.rawValue, $0.value) }), forKey: dayWeightsKey)
        UserDefaults.standard.set(Dictionary(uniqueKeysWithValues: weightsNight.map { ($0.key.rawValue, $0.value) }), forKey: nightWeightsKey)
    }

    private static func defaultWeights() -> [PromptCategory: Double] {
        Dictionary(uniqueKeysWithValues: PromptCategory.allCases.map { ($0, 1.0) })
    }

    private static func loadWeights(forKey key: String) -> [PromptCategory: Double] {
        guard let raw = UserDefaults.standard.dictionary(forKey: key) as? [String: Double] else {
            return defaultWeights()
        }
        var out = defaultWeights()
        for (k, v) in raw {
            if let cat = PromptCategory(rawValue: k) {
                out[cat] = min(2.0, max(0.3, v))
            }
        }
        return out
    }

    nonisolated private static func loadJSON<T: Decodable>(filename: String, from bundle: Bundle) -> T? {
        guard let url = bundle.url(forResource: filename, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}
