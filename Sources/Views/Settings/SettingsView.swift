import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: LedgerStore
    @EnvironmentObject private var storeManager: StoreManager
    @Environment(\.openURL) private var openURL

    @State private var sharePayload: SharePayload?
    @State private var safariTarget: SafariTarget?
    @State private var showPaywall = false
    @State private var showResetConfirm = false
    @State private var showClearConfirm = false
    @State private var exportError: String?

    private var isPro: Bool { storeManager.isPro }

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    var body: some View {
        NavigationStack {
            List {
                dataSection
                aboutSection
                contactSection

                Section {
                    VStack(spacing: 5) {
                        Text("数据只存在这台 iPhone 上")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(Theme.muted)
                        Text("不联网、不连接钱包、不需要私钥，也没有任何分析 SDK。")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .navigationTitle("设置")
            .sheet(item: $sharePayload) { payload in
                ShareSheet(url: payload.url)
                    .ignoresSafeArea()
            }
            .sheet(item: $safariTarget) { target in
                SafariView(url: target.url)
                    .ignoresSafeArea()
            }
            .sheet(isPresented: $showPaywall) {
                ProPaywallView(reason: "CSV 导出是 Pro 功能")
            }
            .alert("恢复示例数据？", isPresented: $showResetConfirm) {
                Button("恢复", role: .destructive) { store.resetToStarter() }
                Button("取消", role: .cancel) {}
            } message: {
                Text("当前的项目、流水、钱包和打卡任务会被示例数据替换，不能恢复。")
            }
            .alert("清空全部账本？", isPresented: $showClearConfirm) {
                Button("清空", role: .destructive) { store.clearAll() }
                Button("取消", role: .cancel) {}
            } message: {
                Text("项目、流水、任务、钱包全部删除，不能恢复。")
            }
        }
    }

    // MARK: - 数据

    private var dataSection: some View {
        Section {
            Button {
                exportCSV()
            } label: {
                HStack {
                    Label("导出 CSV 账本", systemImage: "square.and.arrow.up")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                    Spacer(minLength: 6)
                    Text(isPro ? "导出" : "Pro")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(isPro ? Theme.green : Theme.gold)
                }
            }

            Button {
                showResetConfirm = true
            } label: {
                Label("恢复示例数据", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
            }

            Button {
                showClearConfirm = true
            } label: {
                Label("清空全部账本", systemImage: "trash")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.rust)
            }

            if let exportError {
                Text(exportError)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.rust)
            }
        } header: {
            Text("数据")
        } footer: {
            Text("CSV 是带 BOM 的 UTF-8，Excel / Numbers 双击就能打开；金额单位统一 USD。")
        }
    }

    // MARK: - 关于

    private var aboutSection: some View {
        Section {
            LabeledContent("版本", value: version)
                .font(.system(size: 13))
            LabeledContent("内购", value: isPro ? "Pro 已解锁" : "免费版")
                .font(.system(size: 13))
            LabeledContent("记录", value: "\(store.recordCount) 条")
                .font(.system(size: 13))
            LabeledContent("项目 / 钱包",
                           value: "\(store.projects.count) / \(store.wallets.count)")
                .font(.system(size: 13))
        } header: {
            Text("关于")
        } footer: {
            Text("DropLedger 是一本空投成本账本：记下 Gas 与领到的奖励，算清楚每个项目回本没有。")
        }
    }

    // MARK: - 联系

    private var contactSection: some View {
        Section {
            Button {
                openSafari("https://x.com/Qgg1688")
            } label: {
                HStack {
                    Label("Follow @Qgg1688 on X", systemImage: "at")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                    Spacer(minLength: 6)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.muted)
                }
            }

            Button {
                if let url = URL(string: "mailto:gegesuiyuan@gmail.com?subject=DropLedger%20Feedback") {
                    openURL(url)
                }
            } label: {
                HStack {
                    Label("写信给作者", systemImage: "envelope")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                    Spacer(minLength: 6)
                    Text("gegesuiyuan@gmail.com")
                        .font(Theme.mono(10.5))
                        .foregroundStyle(Theme.muted)
                }
            }

            Button {
                openSafari("https://qinjiasu.github.io/DropLedger/privacy-policy.html")
            } label: {
                Label("隐私政策", systemImage: "hand.raised")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
            }

            Button {
                openSafari("https://qinjiasu.github.io/DropLedger/support.html")
            } label: {
                Label("技术支持", systemImage: "questionmark.circle")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
            }
        } header: {
            Text("联系与支持")
        }
    }

    // MARK: - 动作

    private func exportCSV() {
        guard isPro else {
            showPaywall = true
            return
        }
        guard let url = CSVExporter.writeFile(projects: store.projects,
                                              entries: store.entries,
                                              wallets: store.wallets) else {
            exportError = "没能生成 CSV 文件，稍后再试一次"
            return
        }
        exportError = nil
        sharePayload = SharePayload(url: url)
    }

    private func openSafari(_ address: String) {
        guard let url = URL(string: address) else { return }
        safariTarget = SafariTarget(url: url)
    }
}
