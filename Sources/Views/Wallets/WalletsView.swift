import SwiftUI

struct WalletsView: View {
    @EnvironmentObject private var store: LedgerStore
    @EnvironmentObject private var storeManager: StoreManager

    @State private var path: [LedgerRoute] = []
    @State private var filter: WalletFilter = .all
    @State private var showNewWallet = false
    @State private var showPaywall = false
    @State private var paywallReason = ""

    private var stats: LedgerStats { store.overallStats }
    private var visibleWallets: [TrackedWallet] { store.sortedWallets(matching: filter) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    summary
                    filterBar
                    walletList
                    DashedAddButton(title: "添加钱包") { startNewWallet() }
                    privacyNote
                    QuietFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationTitle("钱包")
            .navigationDestination(for: LedgerRoute.self) { route in
                LedgerRouteView(route: route)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        startNewWallet()
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("添加钱包")
                }
            }
            .sheet(isPresented: $showNewWallet) {
                WalletEditorView(mode: .create)
            }
            .sheet(isPresented: $showPaywall) {
                ProPaywallView(reason: paywallReason)
            }
        }
    }

    // MARK: - 汇总

    private var summary: some View {
        LedgerCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(store.wallets.count) 个钱包")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: 8)
                    Text("净 " + Money.signed(stats.net))
                        .font(Theme.mono(13, weight: .semibold))
                        .foregroundStyle(Theme.pnlColor(stats.net))
                }

                Rectangle().fill(Theme.rule).frame(height: 1)

                HStack(alignment: .top, spacing: 8) {
                    MetricColumn(title: "投入", value: Money.usd(stats.cost))
                    MetricColumn(title: "已收回", value: Money.usd(stats.claimed))
                    MetricColumn(title: "回收率", value: recoveryText, isTrailing: true)
                }
            }
        }
    }

    private var recoveryText: String {
        guard stats.cost > 0 else { return "—" }
        return Money.percent(stats.claimed / stats.cost * 100)
    }

    // MARK: - 筛选

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(WalletFilter.allCases) { item in
                    FilterChip(
                        title: item.label,
                        count: store.walletCount(for: item),
                        isOn: filter == item
                    ) {
                        filter = item
                    }
                }
            }
            .padding(.vertical, 1)
        }
    }

    // MARK: - 钱包列表

    @ViewBuilder
    private var walletList: some View {
        if store.wallets.isEmpty {
            emptyState(title: "还没有钱包",
                       detail: "填个标签和公开地址，就能分钱包看投入。不需要私钥，也不连接钱包。")
        } else if visibleWallets.isEmpty {
            emptyState(title: "这个分组里没有钱包", detail: "换个分组看看")
        } else {
            VStack(spacing: 11) {
                ForEach(visibleWallets) { wallet in
                    Button {
                        path.append(.wallet(wallet.id))
                    } label: {
                        WalletCardView(
                            wallet: wallet,
                            stats: store.stats(forWallet: wallet.id),
                            projects: store.walletProjects(wallet.id),
                            dueCount: dueCount(for: wallet)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func dueCount(for wallet: TrackedWallet) -> Int {
        let projectIDs = Set(store.walletProjects(wallet.id).map(\.id))
        return store.tasks.filter { projectIDs.contains($0.projectID) && $0.isDue }.count
    }

    private func emptyState(title: String, detail: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.ink2)
            Text(detail)
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .padding(.horizontal, 18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Theme.line, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
        )
    }

    private var privacyNote: some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: "lock.shield")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.green)
            Text("这里只是你自己的花名册：不连接钱包、不读余额、不需要私钥，地址也只存在这台手机上。")
                .font(.system(size: 11))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 2)
    }

    // MARK: - 新建 / 付费墙

    private func startNewWallet() {
        if store.canAddWallet(isPro: storeManager.isPro) {
            showNewWallet = true
        } else {
            openPaywall("免费版最多 \(LedgerLimits.freeWallets) 个钱包")
        }
    }

    private func openPaywall(_ reason: String) {
        paywallReason = reason
        showPaywall = true
    }
}
