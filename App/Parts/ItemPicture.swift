import AlmirahCore
import SwiftUI
import UIKit

/// Shows the photo of a piece of clothing, or a drawing in its colour.
struct ItemPicture: View {
    let kind: ClothingKind
    let colour: ItemColour
    let photo: UIImage?

    init(kind: ClothingKind, colour: ItemColour, photo: UIImage?) {
        self.kind = kind
        self.colour = colour
        self.photo = photo
    }

    init(_ item: ClothingItem) {
        self.init(
            kind: item.kind,
            colour: item.colour,
            photo: item.photoFile.flatMap { PhotoStore.image(named: $0) })
    }

    var body: some View {
        // The empty colour sets the size, so tall photos can't stretch the layout.
        Theme.pictureBack
            .overlay {
                if let photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                } else {
                    GarmentShape(kind: kind)
                        .fill(colour.color)
                        .overlay {
                            GarmentShape(kind: kind)
                                .stroke(Color.black.opacity(0.25), lineWidth: 1)
                        }
                        .padding(14)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .accessibilityHidden(true)
    }
}
