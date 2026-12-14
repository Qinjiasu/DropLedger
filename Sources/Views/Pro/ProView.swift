import SwiftUI

struct ProView: View {
    @EnvironmentObject private var store: LedgerStore
    @EnvironmentObject private var storeManager: StoreManager

    @State private var safariTarget: SafariTarget?

    private var isPro: Bool { storeManager.isPro }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    hero
                    comparison
                    quotaBox
                    footerLinks
                    QuietFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationTitle("Pro")
            .sheet(item: $safariTarget) { target in
                SafariView(url: target.url)
                    .ignoresSafeArea()
            }
        }
    }

    // MARK: - 主视觉

    private var hero: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("DROP LEDGER PRO")
                .font(Theme.mono(9.5, weight: .medium))
                .tracking(2.6)
                .foregroundStyle(Color(hex: "8A6E18"))

            Text("\(storeManager.displayPrice) 终身买断")
                .font(Theme.display(27, weight: .bold))
                .foregroundStyle(Color(hex: "2A2313"))
                .padding(.top, 6)

            Text("一次付费，永久解锁 · 无订阅、无续费")
                .font(.system(size: 12.5))
                .foregroundStyle(Color(hex: "5B4A20"))
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 6) {
                featureLine("项目数量不限（免费版 \(LedgerLimits.freeProjects) 个）")
                featureLine("钱包数量不限（免费版 \(LedgerLimits.freeWallets) 个）")
                featureLine("CSV 账本导出，Excel / Numbers 直接打开")
                featureLine("逐项目回本分析：还差多少才回本")
            }
            .padding(.top, 13)

            Button {
                if isPro { return }
                Task { _ = await storeManager.purchasePro() }
            } label: {
                HStack(spacing: 6) {
                    if storeManager.isPurchasing {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(Color(hex: "F5EFDC"))
                    } else {
                        Text(isPro ? "已解锁 Pro ✓" : "以 \(storeManager.displayPrice) 解锁终身版")
                            .font(.system(size: 14, weight: .bold))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .foregroundStyle(Color(hex: "F5EFDC"))
                .background(
                    RoundedRectangle(cornerRadius: 11)
                        .fill(Color(hex: "1E3029"))
                )
            }
            .buttonStyle(.plain)
            .disabled(storeManager.isPurchasing || isPro)
            .padding(.top, 15)

            if let error = storeManager.errorMessage {
                Text(error)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.rust)
                    .padding(.top, 8)
            }

            Text("App Store 一次性内购 · com.qgg.dropledger.pro.lifetime")
                .font(Theme.mono(9.5))
                .foregroundStyle(Color(hex: "6B5A28"))
                .padding(.top, 9)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color(hex: "F7EFD8"), Color(hex: "EFE1BC")],
                                   startPoint: .topLeading,
                                   endPoint: .bottomTrailing)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color(hex: "A0821E").opacity(0.4), lineWidth: 1)
        )
    }

    private func featureLine(_ text: String) -> some View {
        HStack(alignment: .center, spacing: 7) {
            Image(systemName: "checkmark")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(Color(hex: "6B5A28"))
                .frame(width: 14, height: 14)
                .background(Circle().fill(Color(hex: "A0821E").opacity(0.16)))
            Text(text)
                .font(.system(size: 12.5))
                .foregroundStyle(Color(hex: "33290F"))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - 对比表

    private var comparison: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(title: "免费版 VS PRO")

            comparisonRow("项目数量", free: "\(LedgerLimits.freeProjects) 个", pro: "不限")
            comparisonRow("钱包数量", free: "\(LedgerLimits.freeWallets) 个", pro: "不限")
            comparisonRow("CSV 账本导出", free: "—", pro: "✓")
            comparisonRow("逐项目回本分析", free: "—", pro: "✓")
            comparisonRow("数据只存本机", free: "✓", pro: "✓")
            comparisonRow("家人共享", free: "—", pro: "✓")
        }
        .padding(.top, 4)
    }

    private func comparisonRow(_ title: String, free: String, pro: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.ink2)
            Spacer(minLength: 6)
            Text(free)
                .font(Theme.mono(11.5))
                .foregroundStyle(Theme.muted)
                .frame(width: 52, alignment: .trailing)
            Text(pro)
                .font(Theme.mono(11.5, weight: .semibold))
                .foregroundStyle(Theme.green)
                .frame(width: 52, alignment: .trailing)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.rule).frame(height: 1)
        }
    }

    // MARK: - 额度

    private var projectQuotaText: String {
        let limit = isPro ? "不限" : "\(LedgerLimits.freeProjects)"
        return "\(store.projects.count) / \(limit)"
    }

    private var walletQuotaText: String {
        let limit = isPro ? "不限" : "\(LedgerLimits.freeWallets)"
        return "\(store.wallets.count) / \(limit)"
    }

    private var quotaBox: some View {
        VStack(alignment: .leading, spacing: 9) {
            SectionLabel(title: "当前额度")

            HStack(alignment: .top, spacing: 8) {
                MetricColumn(title: "项目", value: projectQuotaText)
                MetricColumn(title: "钱包", value: walletQuotaText)
                MetricColumn(title: "记录", value: "\(store.recordCount)", isTrailing: true)
            }

            Button {
                Task { await storeManager.restorePurchases() }
            } label: {
                Text("恢复购买")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
        }
        .padding(.top, 4)
    }

    // MARK: - 页脚链接

    private var footerLinks: some View {
        VStack(spacing: 0) {
            SectionLabel(title: "关于")
            linkRow("隐私政策", url: "https://qinjiasu.github.io/DropLedger/privacy-policy.html")
            linkRow("技术支持", url: "https://qinjiasu.github.io/DropLedger/support.html")
            linkRow("关注 @Qgg1688 on X", url: "https://x.com/Qgg1688")
        }
        .padding(.top, 4)
    }

    private func linkRow(_ title: String, url: String) -> some View {
        Button {
            if let target = URL(string: url) {
                safariTarget = SafariTarget(url: target)
            }
        } label: {
            HStack {
                Text(title)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.ink2)
                Spacer(minLength: 6)
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) {
                Rectangle().fill(Theme.rule).frame(height: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
