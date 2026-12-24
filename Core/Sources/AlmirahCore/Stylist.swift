import Foundation

/// A top and a bottom, plus shoes if you have added any.
public struct Outfit: Equatable, Sendable {
    public let top: ClothingItem
    public let bottom: ClothingItem
    public let shoes: ClothingItem?

    public init(top: ClothingItem, bottom: ClothingItem, shoes: ClothingItem?) {
        self.top = top
        self.bottom = bottom
        self.shoes = shoes
    }

    public var items: [ClothingItem] { [top, bottom, shoes].compactMap { $0 } }
}

/// What the Today screen should show.
public enum Suggestion: Equatable, Sendable {
    case ready(Outfit)
    /// You haven't added any clothes of this kind yet.
    case nothingAdded(ClothingKind)
    /// You own some, but they are all in the laundry.
    case allInLaundry(ClothingKind)
}

/// Decides what you should wear.
public struct Stylist: Sendable {
    /// After this many days, an item counts as fully "forgotten".
    public static let forgottenAfterDays = 60.0

    public init() {}

    /// How much an item deserves to be worn, from 0 to 1.
    /// 60% is how long ago you wore it. 40% is how rarely you wear it.
    public func score(
        _ item: ClothingItem,
        mostWorn: Int,
        today: Date,
        calendar: Calendar = .current
    ) -> Double {
        let recency: Double
        if let days = item.daysSinceWorn(today: today, calendar: calendar) {
            recency = min(Double(days), Self.forgottenAfterDays) / Self.forgottenAfterDays
        } else {
            recency = 1
        }
        let rarity = mostWorn == 0 ? 1 : 1 - Double(item.timesWorn) / Double(mostWorn)
        return 0.6 * recency + 0.4 * rarity
    }

    /// Picks an outfit from the clean clothes.
    /// `timesShown` counts how often each item was already suggested today,
    /// so "Show another" really shows something different.
    public func suggest(
        from wardrobe: [ClothingItem],
        timesShown: [UUID: Int] = [:],
        today: Date = Date(),
        calendar: Calendar = .current
    ) -> Suggestion {
        for needed in [ClothingKind.top, .bottom] {
            let owned = wardrobe.filter { $0.kind == needed }
            if owned.isEmpty { return .nothingAdded(needed) }
            if owned.allSatisfy(\.needsWash) { return .allInLaundry(needed) }
        }

        func ranked(_ kind: ClothingKind) -> [(item: ClothingItem, points: Double)] {
            let owned = wardrobe.filter { $0.kind == kind }
            let mostWorn = owned.map(\.timesWorn).max() ?? 0
            return owned
                .filter { !$0.needsWash }
                .map { item in
                    let shownPenalty = 0.5 * Double(timesShown[item.id, default: 0])
                    let points = score(item, mostWorn: mostWorn, today: today, calendar: calendar)
                    return (item, points - shownPenalty)
                }
                .sorted { a, b in
                    // The id breaks ties, so the same wardrobe always gives the same answer.
                    a.points != b.points ? a.points > b.points : a.item.id.uuidString < b.item.id.uuidString
                }
        }

        let tops = ranked(.top)
        let bottoms = ranked(.bottom)
        var best = (top: tops[0].item, bottom: bottoms[0].item)
        var bestPoints = -Double.infinity
        for top in tops {
            for bottom in bottoms {
                let points = top.points + bottom.points
                    + Self.colourBonus(top.item.colour, bottom.item.colour)
                if points > bestPoints {
                    bestPoints = points
                    best = (top.item, bottom.item)
                }
            }
        }
        return .ready(Outfit(top: best.top, bottom: best.bottom, shoes: ranked(.shoes).first?.item))
    }

    /// A small nudge towards colours that go together.
    static func colourBonus(_ a: ItemColour, _ b: ItemColour) -> Double {
        if a.isNeutral != b.isNeutral { return 0.15 }   // one plain, one colourful
        if a.isNeutral { return a == b ? 0 : 0.1 }      // two plain colours
        return 0                                        // two bright colours
    }
}
