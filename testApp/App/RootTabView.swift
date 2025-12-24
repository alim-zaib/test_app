import SwiftUI

struct RootTabView: View {
    let store: any AppDataStore

    var body: some View {
        TabView {
            NavigationStack {
                TodayView(store: store)
            }
            .tabItem { Label("Today", systemImage: "house") }

            NavigationStack {
                SearchView(store: store)
            }
            .tabItem { Label("Search", systemImage: "magnifyingglass") }

            NavigationStack {
                SettingsView(store: store)
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
