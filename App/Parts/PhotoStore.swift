import UIKit

/// Saves clothing photos on the iPhone. Nothing is uploaded anywhere.
enum PhotoStore {
    private static let folder = URL.applicationSupportDirectory.appending(path: "Photos")
    private static let cache = NSCache<NSString, UIImage>()

    /// Shrinks and saves a photo. Returns its file name, or `nil` if it couldn't be saved.
    static func save(_ image: UIImage) -> String? {
        let name = UUID().uuidString + ".jpg"
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: folder.appending(path: name), options: .atomic)
        } catch {
            return nil
        }
        cache.setObject(image, forKey: name as NSString)
        return name
    }

    static func image(named name: String) -> UIImage? {
        if let saved = cache.object(forKey: name as NSString) { return saved }
        guard let image = UIImage(contentsOfFile: folder.appending(path: name).path(percentEncoded: false))
        else { return nil }
        cache.setObject(image, forKey: name as NSString)
        return image
    }

    static func delete(_ name: String?) {
        guard let name else { return }
        cache.removeObject(forKey: name as NSString)
        try? FileManager.default.removeItem(at: folder.appending(path: name))
    }

    /// Photos straight from the camera are huge, so make them smaller first.
    static func shrink(_ data: Data, longestSide: CGFloat = 900) async -> UIImage? {
        guard let image = UIImage(data: data) else { return nil }
        let scale = min(1, longestSide / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return await image.byPreparingThumbnail(ofSize: size)
    }
}
