import AlmirahCore
import SwiftUI

/// Everything you own, grouped by kind.
struct ClothesScreen: View {
    @Environment(Wardrobe.self) private var wardrobe
    @State private var isAdding = false
    @State private var editing: ClothingItem?
    @State private var isConfirmingDeleteAll = false

    private let columns = [GridItem(.adaptive(minimum: 100), spacing: 12, alignment: .top)]

    var body: some View {
        NavigationStack {
            Group {
                if wardrobe.items.isEmpty { emptyState } else { grid }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Clothes")
            .toolbar {
                if !wardrobe.items.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Menu("More", systemImage: "ellipsis.circle") {
                            Button("Delete all clothes", systemImage: "trash", role: .destructive) {
                                isConfirmingDeleteAll = true
                            }
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add clothes", systemImage: "plus") { isAdding = true }
                }
            }
            .sheet(isPresented: $isAdding) { ItemForm(editing: nil) }
            .sheet(item: $editing) { ItemForm(editing: $0) }
            .confirmationDialog(
                "Delete all \(wardrobe.items.count) items?",
                isPresented: $isConfirmingDeleteAll,
                titleVisibility: .visible
            ) {
                Button("Delete all clothes", role: .destructive) { deleteEverything() }
            } message: {
                Text("This can't be undone.")
            }
        }
    }

    private var grid: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 28) {
                ForEach(ClothingKind.allCases) { kind in
                    let items = wardrobe.items.filter { $0.kind == kind }
                    if !items.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(kind.pluralName)
                                .font(.title3.bold())
                                .accessibilityAddTraits(.isHeader)
                            LazyVGrid(columns: columns, alignment: .leading, spacing: 18) {
                                ForEach(items) { item in tile(item) }
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }

    private func tile(_ item: ClothingItem) -> some View {
        Button {
            editing = item
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                ItemPicture(item)
                    .aspectRatio(0.9, contentMode: .fit)
                    .opacity(item.needsWash ? 0.45 : 1)
                Text(item.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(item.needsWash ? "In the laundry" : "Worn \(item.timesWorn)×")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            if item.needsWash {
                Button("Mark as washed", systemImage: "checkmark") { wardrobe.markClean([item.id]) }
            } else {
                Button("Send to laundry", systemImage: "washer") { wardrobe.sendToLaundry(item.id) }
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Your almirah is empty", systemImage: "tshirt")
        } description: {
            Text("Add the clothes you own, or fill it with samples to look around.")
        } actions: {
            Button("Add clothes") { isAdding = true }
                .buttonStyle(.borderedProminent)
            Button("Try sample clothes") { wardrobe.add(SampleClothes.make()) }
        }
    }

    private func deleteEverything() {
        let photos = wardrobe.items.map(\.photoFile)
        wardrobe.deleteEverything()
        photos.forEach { PhotoStore.delete($0) }
    }
}
