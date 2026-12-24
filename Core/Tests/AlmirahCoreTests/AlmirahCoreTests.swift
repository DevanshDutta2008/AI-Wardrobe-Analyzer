import XCTest
@testable import AlmirahCore

final class AlmirahCoreTests: XCTestCase {
    let today = Date(timeIntervalSince1970: 1_798_000_000)

    func item(_ name: String, _ kind: ClothingKind, _ colour: ItemColour = .black,
              worn: Int = 0, daysAgo: Int? = nil, wash: Bool = false) -> ClothingItem {
        ClothingItem(name: name, kind: kind, colour: colour, timesWorn: worn,
                     lastWorn: daysAgo.map { today.addingTimeInterval(Double(-$0) * 86_400) },
                     addedOn: today, needsWash: wash)
    }

    func wardrobe(_ items: [ClothingItem], file: URL? = nil) -> Wardrobe {
        Wardrobe(file: file, items: items, now: { self.today })
    }

    func outfit(_ suggestion: Suggestion) throws -> Outfit {
        guard case .ready(let outfit) = suggestion else {
            XCTFail("Expected an outfit, got \(suggestion)")
            throw CocoaError(.featureUnsupported)
        }
        return outfit
    }

    func names(_ suggestion: Suggestion) -> [String]? {
        guard case .ready(let outfit) = suggestion else { return nil }
        return outfit.items.map(\.name)
    }

    func testForgottenClothesWin() {
        let w = wardrobe([
            item("Favourite", .top, worn: 20, daysAgo: 1),
            item("Forgotten", .top, worn: 2, daysAgo: 50),
            item("Jeans", .bottom, .navy),
        ])
        XCTAssertEqual(names(w.suggestion), ["Forgotten", "Jeans"])
    }

    func testRarelyWornWinsWhenBothWereWornOnTheSameDay() {
        let w = wardrobe([
            item("Often", .top, worn: 20, daysAgo: 5),
            item("Rarely", .top, worn: 1, daysAgo: 5),
            item("Jeans", .bottom, .navy),
        ])
        XCTAssertEqual(names(w.suggestion), ["Rarely", "Jeans"])
    }

    func testDirtyClothesAreNeverSuggested() {
        let w = wardrobe([
            item("Dirty", .top, daysAgo: 60, wash: true),
            item("Clean", .top, worn: 9, daysAgo: 1),
            item("Jeans", .bottom),
        ])
        XCTAssertEqual(names(w.suggestion), ["Clean", "Jeans"])
    }

    func testSaysWhatIsMissing() {
        XCTAssertEqual(wardrobe([]).suggestion, .nothingAdded(.top))
        XCTAssertEqual(wardrobe([item("Tee", .top)]).suggestion, .nothingAdded(.bottom))
        XCTAssertEqual(
            wardrobe([item("Tee", .top), item("Jeans", .bottom, wash: true)]).suggestion,
            .allInLaundry(.bottom))
    }

    func testWearingSendsClothesButNotShoesToLaundry() throws {
        let w = wardrobe([item("Tee", .top), item("Jeans", .bottom), item("Sneakers", .shoes)])
        w.wear(try outfit(w.suggestion))
        XCTAssertEqual(w.laundry.map(\.name), ["Tee", "Jeans"])
        XCTAssertEqual(w.items.map(\.timesWorn), [1, 1, 1])
        XCTAssertEqual(w.wornToday.count, 3)
        XCTAssertEqual(w.outfitWornToday?.items.map(\.name), ["Tee", "Jeans", "Sneakers"])
        XCTAssertEqual(w.suggestion, .allInLaundry(.top))
        w.markAllClean()
        XCTAssertTrue(w.laundry.isEmpty)
        XCTAssertNotNil(names(w.suggestion))
    }

    func testUndoPutsEverythingBack() throws {
        let start = [item("Tee", .top, worn: 3, daysAgo: 4), item("Jeans", .bottom)]
        let w = wardrobe(start)
        w.wear(try outfit(w.suggestion))
        XCTAssertTrue(w.canUndoWear)
        w.undoWear()
        XCTAssertEqual(w.items, start)
        XCTAssertFalse(w.canUndoWear)
    }

    func testShowAnotherChangesBothPieces() throws {
        let w = wardrobe([
            item("A", .top), item("B", .top), item("C", .bottom), item("D", .bottom),
        ])
        let first = try outfit(w.suggestion)
        w.showAnother()
        let second = try outfit(w.suggestion)
        XCTAssertNotEqual(first.top, second.top)
        XCTAssertNotEqual(first.bottom, second.bottom)
    }

    func testPlainGoesWithColourful() {
        let w = wardrobe([
            item("Red tee", .top, .red),
            item("Green trousers", .bottom, .green),
            item("Beige chinos", .bottom, .beige),
        ])
        XCTAssertEqual(names(w.suggestion), ["Red tee", "Beige chinos"])
    }

    func testClothesAreStillThereAfterReopening() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("wardrobe.json")
        let first = wardrobe([], file: file)
        first.add(item("Tee", .top, .red, worn: 2, daysAgo: 3))
        XCTAssertNil(first.problem)
        let second = wardrobe([], file: file)
        XCTAssertEqual(second.items, first.items)
        second.delete(second.items[0].id)
        XCTAssertTrue(wardrobe([], file: file).items.isEmpty)
    }

    func testANewDayStartsFresh() throws {
        var clock = today
        let w = Wardrobe(file: nil, items: [item("Tee", .top), item("Jeans", .bottom)], now: { clock })
        w.wear(try outfit(w.suggestion))
        XCTAssertNotNil(w.outfitWornToday)
        clock = today.addingTimeInterval(86_400)
        w.refreshSuggestion()
        XCTAssertNil(w.outfitWornToday)
    }

    func testDamagedFileIsKept() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("wardrobe.json")
        try Data("oops".utf8).write(to: file)
        let w = wardrobe([], file: file)
        XCTAssertNotNil(w.problem)
        let backup = folder.appendingPathComponent("wardrobe.damaged.json")
        XCTAssertEqual(try String(contentsOf: backup, encoding: .utf8), "oops")
    }

    func testLastWornText() {
        XCTAssertEqual(item("x", .top).lastWornText(today: today), "Never worn")
        XCTAssertEqual(item("x", .top, daysAgo: 0).lastWornText(today: today), "Worn today")
        XCTAssertEqual(item("x", .top, daysAgo: 1).lastWornText(today: today), "Last worn yesterday")
        XCTAssertEqual(item("x", .top, daysAgo: 9).lastWornText(today: today), "Last worn 9 days ago")
    }
}
