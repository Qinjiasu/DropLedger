import SwiftUI

struct ContentView: View {
    @State private var selection: AppTab = .ledger

    var body: some View {
        TabView(selection: $selection) {
            LedgerView()
                .tabItem { Label("账本", systemImage: "book.closed.fill") }
                .tag(AppTab.ledger)

            WalletsView()
                .tabItem { Label("钱包", systemImage: "wallet.pass.fill") }
                .tag(AppTab.wallets)

            ProView()
                .tabItem { Label("Pro", systemImage: "crown.fill") }
                .tag(AppTab.pro)

            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(Theme.green)
    }
}

enum AppTab: Hashable {
    case ledger
    case wallets
    case pro
    case settings
}
