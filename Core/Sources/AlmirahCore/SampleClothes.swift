import Foundation

/// Pretend clothes for trying the app out and for screenshots.
public enum SampleClothes {
    public static func make(today: Date = Date()) -> [ClothingItem] {
        func item(
            _ name: String, _ kind: ClothingKind, _ colour: ItemColour,
            worn: Int, daysAgo: Int?, wash: Bool = false
        ) -> ClothingItem {
            ClothingItem(
                name: name, kind: kind, colour: colour, timesWorn: worn,
                lastWorn: daysAgo.flatMap { Calendar.current.date(byAdding: .day, value: -$0, to: today) },
                addedOn: Calendar.current.date(byAdding: .day, value: -90, to: today) ?? today,
                needsWash: wash)
        }
        return [
            item("Black college tee", .top, .black, worn: 21, daysAgo: 2, wash: true),
            item("White linen shirt", .top, .white, worn: 6, daysAgo: 19),
            item("Mustard kurta", .top, .yellow, worn: 2, daysAgo: 48),
            item("Blue check shirt", .top, .blue, worn: 9, daysAgo: 11),
            item("Green polo", .top, .green, worn: 4, daysAgo: 26),
            item("Blue jeans", .bottom, .blue, worn: 24, daysAgo: 1, wash: true),
            item("Beige chinos", .bottom, .beige, worn: 7, daysAgo: 16),
            item("Black trousers", .bottom, .black, worn: 3, daysAgo: 34),
            item("White sneakers", .shoes, .white, worn: 30, daysAgo: 1),
            item("Brown sandals", .shoes, .brown, worn: 8, daysAgo: 14),
            item("Grey hoodie", .extra, .grey, worn: 12, daysAgo: 5, wash: true),
            item("Denim jacket", .extra, .navy, worn: 3, daysAgo: 40),
        ]
    }
}
