import SwiftUI

@main
struct testAppApp: App {
    private let store: any AppDataStore = FileAppDataStore()

    var body: some Scene {
        WindowGroup {
            RootTabView(store: store)
        }
    }
}
