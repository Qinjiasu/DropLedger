import SwiftUI

struct BreakevenDetailView: View {
    @EnvironmentObject private var store: LedgerStore
    @EnvironmentObject private var storeManager: StoreManager
    @State private var showPaywall = false

    private var stats: LedgerStats { store.overallStats }
    private var rows: [BreakevenItem] { store.breakevenRows() }

    var body: some View {
        Group {
            if storeManager.isPro {
                proContent
            } else {
                lockedContent
            }
        }
        .navigationTitle("回本分析")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) {
            ProPaywallView(reason: "回本分析是 Pro 功能")
        }
    }

    // MARK: - Pro

    private var proContent: some View {
        List {
            Section {
                HStack(alignment: .top, spacing: 8) {
                    MetricColumn(title: "已回本", value: "\(stats.backCount) / \(stats.liveCount)")
                    MetricColumn(title: "还差合计", value: Money.usd(stats.gap),
                                 valueColor: Theme.rust, isTrailing: true)
                }
                .padding(.vertical, 2)
            } header: {
                Text("进行中的项目")
            } footer: {
                Text("回本 = 已领奖励 ≥ 投入的 Gas / 手续费。归档项目不计入。")
            }

            Section {
                if rows.isEmpty {
                    Text("进行中的项目一个都没有")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.muted)
                } else {
                    ForEach(rows) { row in
                        NavigationLink(value: LedgerRoute.project(row.project.id)) {
                            BreakevenRow(project: row.project, stats: row.stats)
                        }
                    }
                }
            } header: {
                Text("逐项目 · 差距大的在前")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
    }

    // MARK: - 免费版

    private var lockedContent: some View {
        VStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(Theme.gold)

            Text("回本分析是 Pro 功能")
                .font(Theme.display(20, weight: .semibold))
                .foregroundStyle(Theme.ink)

            Text("逐项目算清楚：Gas 收回来没有、还差多少才回本。\(storeManager.displayPrice) 终身买断，不订阅。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Button {
                showPaywall = true
            } label: {
                Text("解锁 Pro")
                    .font(.system(size: 14.5, weight: .bold))
                    .foregroundStyle(Theme.paper)
                    .padding(.horizontal, 26)
                    .padding(.vertical, 11)
                    .background(Capsule().fill(Theme.ink))
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.paper)
    }
}

private struct BreakevenRow: View {
    let project: AirdropProject
    let stats: ProjectStats

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(project.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text("投入 \(Money.usd(stats.cost)) · 收回 \(Money.usd(stats.claimed))")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.muted)
            }

            Spacer(minLength: 6)

            Text(stats.isBack ? "已回本" : "差 " + Money.usd(stats.gap))
                .font(Theme.mono(11.5, weight: .semibold))
                .foregroundStyle(stats.isBack ? Theme.green : Theme.rust)
        }
        .padding(.vertical, 2)
    }
}
