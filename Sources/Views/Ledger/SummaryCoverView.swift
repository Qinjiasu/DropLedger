import SwiftUI

/// 账本封面：整本账的净收益与投入 / 已领 / ROI。
struct SummaryCoverView: View {
    let stats: LedgerStats
    let projectCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("DROP LEDGER")
                    .font(Theme.mono(9.5, weight: .medium))
                    .tracking(2.4)
                    .foregroundStyle(Theme.coverMuted)
                Spacer(minLength: 8)
                Text("\(projectCount) 个项目")
                    .font(Theme.mono(9.5))
                    .foregroundStyle(Theme.coverMuted)
            }

            Text(Money.signed(stats.net))
                .font(Theme.mono(34, weight: .bold))
                .foregroundStyle(Theme.coverText)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.top, 6)

            Text("净收益")
                .font(.system(size: 11))
                .foregroundStyle(Theme.coverMuted)
                .padding(.top, 1)

            Rectangle()
                .fill(Theme.coverText.opacity(0.28))
                .frame(height: 2)
                .padding(.top, 10)

            HStack(alignment: .top, spacing: 10) {
                coverMetric(title: "投入 GAS / FEE", value: Money.usd(stats.cost))
                coverMetric(title: "已领奖励", value: Money.usd(stats.claimed))
                coverMetric(title: "ROI", value: Money.roi(stats.roi),
                            color: stats.net >= 0 ? Color(hex: "7EE0A2") : Color(hex: "F0A08B"))
            }
            .padding(.top, 10)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "1E3029"), Color(hex: "0F1A15")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.coverText.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.22), radius: 14, x: 0, y: 8)
    }

    private func coverMetric(title: String, value: String, color: Color = Theme.coverText) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(Theme.mono(8.5))
                .tracking(0.9)
                .foregroundStyle(Theme.coverMuted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(value)
                .font(Theme.mono(14.5, weight: .semibold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
