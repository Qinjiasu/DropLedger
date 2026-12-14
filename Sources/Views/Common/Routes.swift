import SwiftUI

/// 三个 Tab 共用的跳转目标。
enum LedgerRoute: Hashable {
    case project(UUID)
    case wallet(UUID)
    case breakeven
}

/// 一处集中注册的跳转目的地，账本页和钱包页都能推。
struct LedgerRouteView: View {
    let route: LedgerRoute

    var body: some View {
        switch route {
        case .project(let id):
            ProjectDetailView(projectID: id)
        case .wallet(let id):
            WalletDetailView(walletID: id)
        case .breakeven:
            BreakevenDetailView()
        }
    }
}
