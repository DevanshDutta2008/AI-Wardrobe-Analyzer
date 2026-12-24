import AlmirahCore
import SwiftUI

/// The inside of the almirah: a top and a bottom on the rail, and shoes on the shelf.
struct OutfitRail: View {
    let outfit: Outfit

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Theme.brass)
                .frame(height: 7)
            HStack(alignment: .top, spacing: 14) {
                hanging(outfit.top)
                hanging(outfit.bottom)
            }
            .padding(.horizontal, 6)
            if let shoes = outfit.shoes {
                shelf(shoes)
                    .padding(.top, 18)
            }
        }
        .padding(16)
        .background(Theme.inside, in: RoundedRectangle(cornerRadius: 18))
    }

    private func hanging(_ item: ClothingItem) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Theme.brass)
                .frame(width: 3, height: 16)
            ItemPicture(item)
                .aspectRatio(0.82, contentMode: .fit)
            details(item)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func shelf(_ item: ClothingItem) -> some View {
        VStack(spacing: 12) {
            Rectangle()
                .fill(Theme.pictureBack)
                .frame(height: 2)
            HStack(spacing: 14) {
                ItemPicture(item)
                    .frame(width: 84, height: 64)
                details(item)
                Spacer(minLength: 0)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func details(_ item: ClothingItem) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.name)
                .font(.headline)
            Text(item.lastWornText())
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
