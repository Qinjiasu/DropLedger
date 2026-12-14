import SwiftUI

/// 钱包卡：三笔数字 + 回收进度 + 挂在这个钱包上的项目。
struct WalletCardView: View {
    let wallet: TrackedWallet
    let stats: WalletStats
    let projects: [AirdropProject]
    let dueCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(wallet.label)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)

                Text(wallet.group.label)
                    .font(.system(size: 10, weight: .semibold))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .foregroundStyle(Theme.ink2)
                    .background(RoundedRectangle(cornerRadius: 3).fill(Theme.paper2))

                Spacer(minLength: 6)

                Text(wallet.shortAddress)
                    .font(Theme.mono(10.5))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }

            HStack(alignment: .top, spacing: 8) {
                MetricColumn(title: "投入", value: Money.usd(stats.cost))
                MetricColumn(title: "已收回", value: Money.usd(stats.claimed))
                MetricColumn(title: "净", value: Money.signed(stats.net),
                             valueColor: Theme.pnlColor(stats.net), isTrailing: true)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.paper2)
                    Capsule()
                        .fill(Theme.green.opacity(0.85))
                        .frame(width: max(3, proxy.size.width * CGFloat(stats.recoveryPercent) / 100))
                }
            }
            .frame(height: 4)

            HStack(spacing: 5) {
                ForEach(projects.prefix(3)) { project in
                    Text(project.name)
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.muted)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .overlay(
                            RoundedRectangle(cornerRadius: 3).stroke(Theme.rule, lineWidth: 1)
                        )
                }

                if projects.isEmpty {
                    Text("暂无交互")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.muted)
                }

                if dueCount > 0 {
                    Text("待打卡 \(dueCount)")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(RoundedRectangle(cornerRadius: 3).fill(Theme.goldSoft))
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.corner).fill(Theme.card))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner).stroke(Theme.line, lineWidth: 1)
        )
        .overlay(alignment: .top) {
            RoundedRectangle(cornerRadius: 2)
                .fill(
                    LinearGradient(colors: [Theme.gold.opacity(0.55), Theme.gold.opacity(0)],
                                   startPoint: .leading,
                                   endPoint: .trailing)
                )
                .frame(height: 2)
                .padding(.horizontal, 13)
        }
    }
}
