import SwiftUI

struct SearchView: View {
    let store: any AppDataStore  // unused for now, kept for later API integration

    var body: some View {
        PlaceholderView(
            title: "Search",
            message: "Product search and barcode scanning will appear here. Manual entry remains available as a fallback.",
            systemImage: "magnifyingglass"
        )
        .navigationTitle("Search")
    }
}
