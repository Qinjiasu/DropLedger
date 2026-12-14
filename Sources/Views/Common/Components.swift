import SwiftUI

/// 筛选条上的一颗胶囊按钮。
struct FilterChip: View {
    let title: String
    let count: Int
    let isOn: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(title)
                    .font(.system(size: 12.5, weight: .semibold))
                Text("\(count)")
                    .font(Theme.mono(10))
                    .foregroundStyle(isOn ? Theme.paper.opacity(0.75) : Theme.muted)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundStyle(isOn ? Theme.paper : Theme.ink2)
            .background(
                Capsule().fill(isOn ? Theme.ink : Theme.card)
            )
            .overlay(
                Capsule().stroke(isOn ? Color.clear : Theme.line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

/// 项目状态的小印章，略微倾斜，像盖在账页上的。
struct StatusStamp: View {
    let status: AirdropProject.Status

    private var color: Color {
        switch status {
        case .active: return Theme.gold
        case .tge: return Theme.green
        case .archived: return Theme.muted
        }
    }

    private var background: Color {
        switch status {
        case .active: return Theme.goldSoft
        case .tge: return Theme.greenSoft
        case .archived: return .clear
        }
    }

    var body: some View {
        Text(status.label)
            .font(.system(size: 9.5, weight: .bold))
            .tracking(1.4)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .foregroundStyle(color)
            .background(RoundedRectangle(cornerRadius: 4).fill(background))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(color, lineWidth: 1.2))
            .rotationEffect(.degrees(-3.5))
    }
}

/// 封面卡 / 明细里的一列数字。
struct MetricColumn: View {
    let title: String
    let value: String
    var valueColor: Color = Theme.ink
    var isTrailing: Bool = false

    var body: some View {
        VStack(alignment: isTrailing ? .trailing : .leading, spacing: 2) {
            Text(title)
                .font(Theme.mono(9.5))
                .tracking(0.8)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.mono(14, weight: .semibold))
                .foregroundStyle(valueColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: isTrailing ? .trailing : .leading)
    }
}

/// 虚线「＋ 新建」按钮。
struct DashedAddButton: View {
    let title: String
    var systemImage: String = "plus"
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: systemImage)
                    .font(.system(size: 12, weight: .bold))
                Text(title)
                    .font(.system(size: 13.5, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .foregroundStyle(Theme.ink2)
            .background(
                RoundedRectangle(cornerRadius: 13)
                    .stroke(Theme.line, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            )
        }
        .buttonStyle(.plain)
    }
}

/// 小标题：大写手工字距，下面一条细线。
struct SectionLabel: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Theme.mono(10))
                .tracking(1.8)
                .foregroundStyle(Theme.muted)
            Spacer(minLength: 8)
            if let trailing {
                Text(trailing)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(.bottom, 6)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.line).frame(height: 1)
        }
    }
}

/// 卡片外框，统一圆角、描边、底色。
struct LedgerCard<Content: View>: View {
    var content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(13)
            .background(RoundedRectangle(cornerRadius: Theme.corner).fill(Theme.card))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.corner).stroke(Theme.line, lineWidth: 1)
            )
    }
}

/// 底部的一行安静小字，含常驻的 @Qgg1688 入口。
struct QuietFooter: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 6) {
            Text("数据只存在这台 iPhone 上 · 不连接钱包 · 不需要私钥")
                .font(.system(size: 11))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)

            Button {
                if let url = URL(string: "https://x.com/Qgg1688") {
                    openURL(url)
                }
            } label: {
                Text("Follow @Qgg1688 on X")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
                    .underline()
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }
}
