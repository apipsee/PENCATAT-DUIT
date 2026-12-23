import SwiftUI

@main
@MainActor
struct CatatanDuitApp: App {
    @StateObject private var store = TransactionStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(store.isDarkMode ? .dark : .light)
        }
    }
}
