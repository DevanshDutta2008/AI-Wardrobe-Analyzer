import Foundation

/// The kinds of clothing the app knows about.
public enum ClothingKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case top, bottom, shoes, extra

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .top: return "Top"
        case .bottom: return "Bottom"
        case .shoes: return "Shoes"
        case .extra: return "Extra"
        }
    }

    public var pluralName: String {
        switch self {
        case .top: return "Tops"
        case .bottom: return "Bottoms"
        case .shoes: return "Shoes"
        case .extra: return "Jackets and extras"
        }
    }

    /// Shoes don't go in the wash after every wear, so they stay available.
    public var goesToLaundryAfterWearing: Bool { self != .shoes }
}

/// The main colour of a piece of clothing.
public enum ItemColour: String, Codable, CaseIterable, Identifiable, Sendable {
    case black, white, grey, beige, brown, navy, blue, green, yellow, orange, red, pink, purple

    public var id: String { rawValue }
    public var name: String { rawValue.capitalized }

    /// Neutral colours go with almost anything.
    public var isNeutral: Bool {
        switch self {
        case .black, .white, .grey, .beige, .brown, .navy: return true
        default: return false
        }
    }
}

/// One piece of clothing.
public struct ClothingItem: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var kind: ClothingKind
    public var colour: ItemColour
    /// The file name of the photo, if there is one. The photo itself is saved separately.
    public var photoFile: String?
    public var timesWorn: Int
    public var lastWorn: Date?
    public var addedOn: Date
    public var needsWash: Bool

    public init(
        id: UUID = UUID(),
        name: String,
        kind: ClothingKind,
        colour: ItemColour,
        photoFile: String? = nil,
        timesWorn: Int = 0,
        lastWorn: Date? = nil,
        addedOn: Date = Date(),
        needsWash: Bool = false
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.colour = colour
        self.photoFile = photoFile
        self.timesWorn = timesWorn
        self.lastWorn = lastWorn
        self.addedOn = addedOn
        self.needsWash = needsWash
    }

    /// How many calendar days ago this was worn. `nil` means never.
    public func daysSinceWorn(today: Date = Date(), calendar: Calendar = .current) -> Int? {
        guard let lastWorn else { return nil }
        let from = calendar.startOfDay(for: lastWorn)
        let to = calendar.startOfDay(for: today)
        return max(0, calendar.dateComponents([.day], from: from, to: to).day ?? 0)
    }

    /// A short sentence for the screen, like "Last worn 12 days ago".
    public func lastWornText(today: Date = Date(), calendar: Calendar = .current) -> String {
        switch daysSinceWorn(today: today, calendar: calendar) {
        case nil: return "Never worn"
        case 0?: return "Worn today"
        case 1?: return "Last worn yesterday"
        case let days?: return "Last worn \(days) days ago"
        }
    }
}
