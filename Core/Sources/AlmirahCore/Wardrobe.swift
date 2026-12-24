import Foundation
import Observation

/// Holds all your clothes and saves them to a file after every change.
/// The screens watch this object and redraw themselves when it changes.
@Observable
public final class Wardrobe {
    public private(set) var items: [ClothingItem] = []
    public private(set) var suggestion: Suggestion = .nothingAdded(.top)
    /// Set when saving or loading fails, so the app can tell the user.
    public var problem: String?

    /// The day the app thinks it is. Updated whenever the app opens.
    public private(set) var today: Date

    private var timesShown: [UUID: Int] = [:]
    private var beforeLastWear: [ClothingItem]?
    private let file: URL?
    private let stylist = Stylist()
    private let now: () -> Date

    /// Pass `nil` for `file` to keep everything in memory only.
    public init(file: URL?, items: [ClothingItem] = [], now: @escaping () -> Date = { Date() }) {
        self.file = file
        self.items = items
        self.now = now
        self.today = now()
        load()
        refreshSuggestion()
    }

    // MARK: Lists the screens need

    public func clean(_ kind: ClothingKind) -> [ClothingItem] {
        items.filter { $0.kind == kind && !$0.needsWash }
    }

    public var laundry: [ClothingItem] { items.filter(\.needsWash) }

    public var wornToday: [ClothingItem] {
        items.filter { $0.daysSinceWorn(today: today) == 0 }
    }

    /// The outfit you put on today, if you've picked one.
    public var outfitWornToday: Outfit? {
        func latest(_ kind: ClothingKind) -> ClothingItem? {
            wornToday
                .filter { $0.kind == kind }
                .max { ($0.lastWorn ?? .distantPast) < ($1.lastWorn ?? .distantPast) }
        }
        guard let top = latest(.top), let bottom = latest(.bottom) else { return nil }
        return Outfit(top: top, bottom: bottom, shoes: latest(.shoes))
    }

    public var canUndoWear: Bool { beforeLastWear != nil }

    // MARK: Adding and changing clothes

    public func add(_ item: ClothingItem) { add([item]) }

    public func add(_ newItems: [ClothingItem]) {
        change { $0.append(contentsOf: newItems) }
    }

    public func update(_ item: ClothingItem) {
        change { items in
            guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
            items[index] = item
        }
    }

    public func delete(_ id: UUID) {
        change { $0.removeAll { $0.id == id } }
    }

    public func deleteEverything() {
        change { $0 = [] }
    }

    // MARK: Wearing and washing

    /// Counts one wear for each item and sends the clothes to the laundry.
    public func wear(_ outfit: Outfit) {
        let before = items
        let worn = Set(outfit.items.map(\.id))
        change { items in
            for index in items.indices where worn.contains(items[index].id) {
                items[index].timesWorn += 1
                items[index].lastWorn = now()
                items[index].needsWash = items[index].kind.goesToLaundryAfterWearing
            }
        }
        beforeLastWear = before
    }

    /// Takes back the last "I wore this".
    public func undoWear() {
        guard let before = beforeLastWear else { return }
        change { $0 = before }
    }

    /// Puts washed clothes back in the wardrobe.
    public func markClean(_ ids: Set<UUID>) {
        change { items in
            for index in items.indices where ids.contains(items[index].id) {
                items[index].needsWash = false
            }
        }
    }

    public func markAllClean() { markClean(Set(laundry.map(\.id))) }

    public func sendToLaundry(_ id: UUID) {
        change { items in
            guard let index = items.firstIndex(where: { $0.id == id }) else { return }
            items[index].needsWash = true
        }
    }

    // MARK: Suggestions

    /// Shows a different outfit.
    public func showAnother() {
        if case .ready(let outfit) = suggestion {
            for item in outfit.items { timesShown[item.id, default: 0] += 1 }
        }
        refreshSuggestion()
    }

    /// Works out the suggestion again. Call this when the app opens, because the day may have changed.
    public func refreshSuggestion() {
        let newToday = now()
        if !Calendar.current.isDate(newToday, inSameDayAs: today) { timesShown = [:] }
        today = newToday
        suggestion = stylist.suggest(from: items, timesShown: timesShown, today: today)
    }

    // MARK: Saving

    /// Every change goes through here, so nothing can forget to save.
    private func change(_ edit: (inout [ClothingItem]) -> Void) {
        var copy = items
        edit(&copy)
        items = copy
        beforeLastWear = nil
        timesShown = [:]
        refreshSuggestion()
        save()
    }

    private func load() {
        guard let file, FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            items = try JSONDecoder().decode([ClothingItem].self, from: Data(contentsOf: file))
        } catch {
            // Keep the unreadable file, so the next save doesn't wipe it out.
            let backup = file.deletingPathExtension().appendingPathExtension("damaged.json")
            try? FileManager.default.removeItem(at: backup)
            try? FileManager.default.moveItem(at: file, to: backup)
            problem = "Your saved clothes couldn't be opened. A copy of the old file was kept."
        }
    }

    private func save() {
        guard let file else { return }
        do {
            try FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(items).write(to: file, options: .atomic)
        } catch {
            problem = "Your last change couldn't be saved. Check that your iPhone has free space."
        }
    }
}
