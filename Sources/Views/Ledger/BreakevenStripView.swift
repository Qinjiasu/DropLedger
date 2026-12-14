import SwiftUI

/// 回本进度：Pro 看逐项目结果，免费版只看到一把锁。
struct BreakevenStripView: View {
    let stats: LedgerStats
    let isPro: Bool
    var onOpen: () -> Void
    var onUnlock: () -> Void

    var body: some View {
        Button(action: isPro ? onOpen : onUnlock) {
            VStack(alignment: .leading, spacing: 9) {
                HStack(alignment: .firstTextBaseline) {
                    Text("回本分析 · BREAKEVEN")
                        .font(Theme.mono(9.5))
                        .tracking(1.6)
                        .foregroundStyle(Theme.muted)
                    Spacer(minLength: 8)
                    if isPro {
                        Text("\(stats.backCount) / \(stats.liveCount) 已回本")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                    } else {
                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 9, weight: .bold))
                            Text("Pro")
                                .font(.system(size: 11, weight: .bold))
                        }
                        .foregroundStyle(Theme.gold)
                    }
                }

                if isPro {
                    progressBar
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("还有 \(max(0, stats.liveCount - stats.backCount)) 个项目没回本")
                            .font(.system(size: 11.5))
                            .foregroundStyle(Theme.muted)
                        Spacer(minLength: 6)
                        Text("还差 \(Money.usd(stats.gap))")
                            .font(Theme.mono(11.5, weight: .semibold))
                            .foregroundStyle(Theme.rust)
                    }
                } else {
                    Text("解锁 Pro 看逐项目还差多少才回本")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.ink2)
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 13)
                    .fill(isPro ? Theme.card : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 13)
                    .stroke(Theme.line, style: StrokeStyle(lineWidth: 1.2, dash: isPro ? [CGFloat]() : [5, 4]))
            )
        }
        .buttonStyle(.plain)
    }

    private var progressBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.paper2)
                Capsule()
                    .fill(
                        LinearGradient(colors: [Theme.green, Theme.green.opacity(0.65)],
                                       startPoint: .leading,
                                       endPoint: .trailing)
                    )
                    .frame(width: max(4, proxy.size.width * CGFloat(stats.breakevenPercent) / 100))
            }
        }
        .frame(height: 6)
    }
}
