import SwiftUI

@main
struct DropLedgerApp: App {
    @StateObject private var store = LedgerStore()
    @StateObject private var storeManager = StoreManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(storeManager)
                .tint(Theme.green)
        }
    }
}
