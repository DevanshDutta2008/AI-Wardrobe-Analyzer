import AlmirahCore
import SwiftUI

/// Suggests what to wear today.
struct TodayScreen: View {
    let openTab: (AppTab) -> Void

    @Environment(Wardrobe.self) private var wardrobe
    /// True after someone has dressed for today but wants to change again.
    @State private var isPickingAgain = false

    var body: some View {
        NavigationStack {
            Group {
                if let worn = wardrobe.outfitWornToday, !isPickingAgain {
                    dressed(worn)
                } else {
                    switch wardrobe.suggestion {
                    case .ready(let outfit): picking(outfit)
                    case .nothingAdded(let kind): nothingAdded(kind)
                    case .allInLaundry(let kind): allInLaundry(kind)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Today")
        }
    }

    private func picking(_ outfit: Outfit) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Picked from your clean clothes.")
                    .foregroundStyle(.secondary)
                OutfitRail(outfit: outfit)
                BigButton("Wear this") {
                    withAnimation {
                        wardrobe.wear(outfit)
                        isPickingAgain = false
                    }
                }
                QuietButton("Show another") {
                    withAnimation { wardrobe.showAnother() }
                }
            }
            .padding()
        }
    }

    private func dressed(_ outfit: Outfit) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("You're dressed. Your clothes are on the laundry list.")
                    .foregroundStyle(.secondary)
                OutfitRail(outfit: outfit)
                if wardrobe.canUndoWear {
                    QuietButton("Undo") {
                        withAnimation { wardrobe.undoWear() }
                    }
                }
                QuietButton("Pick another outfit") {
                    withAnimation { isPickingAgain = true }
                }
            }
            .padding()
        }
    }

    private func nothingAdded(_ kind: ClothingKind) -> some View {
        ContentUnavailableView {
            Label("Add your \(kind.pluralName.lowercased())", systemImage: "tshirt")
        } description: {
            Text("Add at least one top and one bottom to get your first outfit.")
        } actions: {
            Button("Go to Clothes") { openTab(.clothes) }
                .buttonStyle(.borderedProminent)
        }
    }

    private func allInLaundry(_ kind: ClothingKind) -> some View {
        ContentUnavailableView {
            Label("No clean \(kind.pluralName.lowercased())", systemImage: "washer")
        } description: {
            Text("They're all in the laundry. Mark some as washed to get an outfit.")
        } actions: {
            Button("Go to Laundry") { openTab(.laundry) }
                .buttonStyle(.borderedProminent)
        }
    }
}
