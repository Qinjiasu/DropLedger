import SwiftUI

/// 碰到免费额度或 Pro 功能时弹出来的付费墙。
struct ProPaywallView: View {
    let reason: String

    @EnvironmentObject private var storeManager: StoreManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    Text("DROP LEDGER PRO")
                        .font(Theme.mono(9.5, weight: .medium))
                        .tracking(2.6)
                        .foregroundStyle(Theme.gold)

                    Text("\(storeManager.displayPrice) 终身买断")
                        .font(Theme.display(24, weight: .bold))
                        .foregroundStyle(Theme.ink)

                    Text(reason + " · 无订阅、无续费")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 14)

                VStack(alignment: .leading, spacing: 12) {
                    featureRow(icon: "infinity", title: "项目不限",
                               detail: "免费版 \(LedgerLimits.freeProjects) 个，Pro 想记多少记多少")
                    featureRow(icon: "wallet.pass", title: "钱包不限",
                               detail: "免费版 \(LedgerLimits.freeWallets) 个，主力 / 小号 / 测试全放进来")
                    featureRow(icon: "square.and.arrow.up", title: "CSV 账本导出",
                               detail: "带 BOM 的 UTF-8，Excel / Numbers 双击就开")
                    featureRow(icon: "chart.line.uptrend.xyaxis", title: "逐项目回本分析",
                               detail: "还差多少才回本，一眼看清")
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Theme.card)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.line, lineWidth: 1))
                )
                .padding(.horizontal, 16)

                Spacer(minLength: 0)

                if let error = storeManager.errorMessage {
                    Text(error)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.rust)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                VStack(spacing: 12) {
                    Button {
                        Task {
                            let success = await storeManager.purchasePro()
                            if success { dismiss() }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            if storeManager.isPurchasing {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(Theme.paper)
                            } else {
                                Text("以 \(storeManager.displayPrice) 解锁终身版")
                                    .font(.system(size: 15.5, weight: .bold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .foregroundStyle(Theme.paper)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.ink))
                    }
                    .buttonStyle(.plain)
                    .disabled(storeManager.isPurchasing)

                    HStack(spacing: 22) {
                        Button("恢复购买") {
                            Task {
                                await storeManager.restorePurchases()
                                if storeManager.isPro { dismiss() }
                            }
                        }
                        Button("以后再说") { dismiss() }
                    }
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(Theme.muted)
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                        .font(.system(size: 14, weight: .semibold))
                }
            }
        }
        .presentationDetents([.large])
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.green)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
