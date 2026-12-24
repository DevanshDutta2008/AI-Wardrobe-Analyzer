import AlmirahCore

// Run this on Windows with:  swift run TryIt
// Change things in Stylist.swift and run it again to see what happens.

let wardrobe = Wardrobe(file: nil, items: SampleClothes.make())

for day in 1...4 {
    guard case .ready(let outfit) = wardrobe.suggestion else {
        print("Day \(day): time to do the laundry!")
        wardrobe.markAllClean()
        continue
    }
    print("Day \(day): " + outfit.items.map(\.name).joined(separator: " + "))
    for item in outfit.items {
        print("   \(item.name): \(item.lastWornText()), worn \(item.timesWorn) times")
    }
    wardrobe.wear(outfit)
}
print("In the laundry: " + wardrobe.laundry.map(\.name).joined(separator: ", "))
