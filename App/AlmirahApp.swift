import AlmirahCore
import SwiftUI

@main
struct AlmirahApp: App {
    @State private var wardrobe: Wardrobe

    init() {
        // The GitHub screenshots start the app with "-sampleClothes YES".
        // Sample clothes stay in memory, so they never touch your real wardrobe.
        if UserDefaults.standard.bool(forKey: "sampleClothes") {
            _wardrobe = State(initialValue: Wardrobe(file: nil, items: SampleClothes.make()))
        } else {
            let file = URL.applicationSupportDirectory.appending(path: "wardrobe.json")
            _wardrobe = State(initialValue: Wardrobe(file: file))
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(wardrobe)
                .tint(Theme.green)
        }
    }
}
