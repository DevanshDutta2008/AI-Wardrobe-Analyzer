import AlmirahCore
import PhotosUI
import SwiftUI
import UIKit

/// The sheet for adding a piece of clothing or changing one.
struct ItemForm: View {
    /// The item being changed, or `nil` when adding a new one.
    let editing: ClothingItem?

    @Environment(Wardrobe.self) private var wardrobe
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var kind: ClothingKind
    @State private var colour: ItemColour
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var newPhoto: UIImage?
    @State private var photoProblem: String?
    @State private var isConfirmingDelete = false

    init(editing: ClothingItem?) {
        self.editing = editing
        _name = State(initialValue: editing?.name ?? "")
        _kind = State(initialValue: editing?.kind ?? .top)
        _colour = State(initialValue: editing?.colour ?? .blue)
    }

    var body: some View {
        NavigationStack {
            Form {
                photoSection
                Section("Details") {
                    TextField("Name, like “Blue check shirt”", text: $name)
                    Picker("Kind", selection: $kind) {
                        ForEach(ClothingKind.allCases) { Text($0.name).tag($0) }
                    }
                }
                Section("Main colour") { swatches }
                if let editing { historySection(editing) }
            }
            .navigationTitle(editing == nil ? "Add clothes" : "Edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(cleanName.isEmpty)
                }
            }
            .task(id: pickedPhoto) { await loadPhoto() }
        }
    }

    private var photoSection: some View {
        Section {
            VStack(spacing: 12) {
                ItemPicture(kind: kind, colour: colour, photo: shownPhoto)
                    .frame(width: 170, height: 190)
                PhotosPicker(selection: $pickedPhoto, matching: .images) {
                    Text(shownPhoto == nil ? "Choose a photo" : "Change photo")
                }
                if let photoProblem {
                    Text(photoProblem)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
    }

    private var swatches: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 10) {
            ForEach(ItemColour.allCases) { choice in
                Button {
                    colour = choice
                } label: {
                    Circle()
                        .fill(choice.color)
                        .overlay { Circle().stroke(Color.primary.opacity(0.2), lineWidth: 1) }
                        .overlay {
                            if choice == colour {
                                Image(systemName: "checkmark")
                                    .font(.headline)
                                    .foregroundStyle(choice.tickColor)
                            }
                        }
                        .frame(width: 40, height: 40)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(choice.name)
                .accessibilityAddTraits(choice == colour ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
    }

    private func historySection(_ item: ClothingItem) -> some View {
        Section {
            LabeledContent("Times worn", value: "\(item.timesWorn)")
            Text(item.lastWornText())
            Button("Delete", role: .destructive) { isConfirmingDelete = true }
                .confirmationDialog(
                    "Delete \(item.name)?",
                    isPresented: $isConfirmingDelete,
                    titleVisibility: .visible
                ) {
                    Button("Delete", role: .destructive) { delete(item) }
                }
        }
    }

    // MARK: What the buttons do

    private var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var shownPhoto: UIImage? {
        newPhoto ?? editing?.photoFile.flatMap { PhotoStore.image(named: $0) }
    }

    private func loadPhoto() async {
        guard let pickedPhoto else { return }
        photoProblem = nil
        let data = try? await pickedPhoto.loadTransferable(type: Data.self)
        var image: UIImage?
        if let data { image = await PhotoStore.shrink(data) }
        // Stop here if a different photo was picked while this one was loading.
        guard !Task.isCancelled else { return }
        if let image {
            newPhoto = image
        } else {
            photoProblem = "That photo couldn't be opened. Try another one."
        }
    }

    private func save() {
        var item = editing ?? ClothingItem(name: cleanName, kind: kind, colour: colour)
        item.name = cleanName
        item.kind = kind
        item.colour = colour
        if let newPhoto {
            guard let file = PhotoStore.save(newPhoto) else {
                photoProblem = "The photo couldn't be saved. Check that your iPhone has free space."
                return
            }
            PhotoStore.delete(item.photoFile)
            item.photoFile = file
        }
        if editing == nil { wardrobe.add(item) } else { wardrobe.update(item) }
        dismiss()
    }

    private func delete(_ item: ClothingItem) {
        wardrobe.delete(item.id)
        PhotoStore.delete(item.photoFile)
        dismiss()
    }
}
