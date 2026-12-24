import AlmirahCore
import SwiftUI

/// Clothes you've worn that need a wash.
struct LaundryScreen: View {
    @Environment(Wardrobe.self) private var wardrobe

    var body: some View {
        NavigationStack {
            Group {
                if wardrobe.laundry.isEmpty { emptyState } else { list }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Laundry")
        }
    }

    private var list: some View {
        List {
            Section {
                ForEach(wardrobe.laundry) { item in row(item) }
            }
        }
        .scrollContentBackground(.hidden)
        .safeAreaInset(edge: .bottom) {
            BigButton("Everything is washed") {
                withAnimation { wardrobe.markAllClean() }
            }
            .padding()
            .background(Theme.background)
        }
    }

    private func row(_ item: ClothingItem) -> some View {
        HStack(spacing: 14) {
            ItemPicture(item)
                .frame(width: 56, height: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.headline)
                Text(item.lastWornText())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Button("Washed") {
                withAnimation { wardrobe.markClean([item.id]) }
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Mark \(item.name) as washed")
        }
        .listRowBackground(Theme.inside)
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No laundry",
            systemImage: "washer",
            description: Text("When you wear an outfit, the clothes show up here until they're washed."))
    }
}
