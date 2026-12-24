import AlmirahCore
import SwiftUI

enum AppTab: String {
    case today, clothes, laundry
}

/// The three tabs at the bottom of the screen.
struct RootView: View {
    @Environment(Wardrobe.self) private var wardrobe
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = AppTab(rawValue: UserDefaults.standard.string(forKey: "tab") ?? "") ?? .today

    var body: some View {
        TabView(selection: $tab) {
            TodayScreen(openTab: { tab = $0 })
                .tabItem { Label("Today", systemImage: "sun.max") }
                .tag(AppTab.today)
            ClothesScreen()
                .tabItem { Label("Clothes", systemImage: "tshirt") }
                .tag(AppTab.clothes)
            LaundryScreen()
                .tabItem { Label("Laundry", systemImage: "washer") }
                .badge(wardrobe.laundry.count)
                .tag(AppTab.laundry)
        }
        .onChange(of: scenePhase) { _, phase in
            // It may be a new day since the app was last open.
            if phase == .active { wardrobe.refreshSuggestion() }
        }
        .alert("Something went wrong", isPresented: showingProblem) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(wardrobe.problem ?? "")
        }
    }

    private var showingProblem: Binding<Bool> {
        Binding(
            get: { wardrobe.problem != nil },
            set: { isShowing in if !isShowing { wardrobe.problem = nil } }
        )
    }
}
