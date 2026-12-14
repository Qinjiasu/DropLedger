import SwiftUI

/// 账本里的一张项目卡：三行数字、ROI、打卡小胶囊。
struct ProjectCardView: View {
    let project: AirdropProject
    let stats: ProjectStats
    let tasks: [CheckInTask]
    var onOpen: () -> Void
    var onCheckIn: (CheckInTask) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 9) {
                    header
                    lines
                    footer
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if !tasks.isEmpty {
                taskChips
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.corner).fill(Theme.card))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner).stroke(Theme.line, lineWidth: 1)
        )
        .opacity(project.status == .archived ? 0.82 : 1)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(project.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)

                Text(project.chain.uppercased())
                    .font(Theme.mono(9))
                    .tracking(0.8)
                    .foregroundStyle(Theme.muted)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3).stroke(Theme.line, lineWidth: 1)
                    )
            }
            Spacer(minLength: 4)
            StatusStamp(status: project.status)
        }
    }

    private var lines: some View {
        VStack(spacing: 0) {
            lineRow(title: "投入 Gas / Fee", value: Money.usd(stats.cost), color: Theme.ink)
            lineRow(title: "已领奖励", value: Money.usd(stats.claimed), color: Theme.ink)
            Rectangle().fill(Theme.line).frame(height: 2).padding(.vertical, 5)
            lineRow(title: "净收益", value: Money.signed(stats.net),
                    color: Theme.pnlColor(stats.net), weight: .bold)
        }
        .padding(.top, 2)
    }

    private func lineRow(title: String,
                         value: String,
                         color: Color,
                         weight: Font.Weight = .semibold) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.muted)
            Spacer(minLength: 8)
            Text(value)
                .font(Theme.mono(13, weight: weight))
                .foregroundStyle(color)
        }
        .padding(.vertical, 3)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Text(Money.roi(stats.roi))
                .font(Theme.mono(11.5, weight: .semibold))
                .foregroundStyle(roiColor)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 4).fill(roiBackground))

            if !stats.isBack && stats.cost > 0 {
                Text("还差 \(Money.usd(stats.gap))")
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.muted)
            } else if stats.isBack {
                Text("已回本")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Theme.green)
            }

            Spacer(minLength: 0)

            if !tasks.isEmpty {
                Text("\(doneTaskCount)/\(tasks.count)")
                    .font(Theme.mono(10))
                    .foregroundStyle(Theme.muted)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Theme.muted)
        }
        .padding(.top, 2)
    }

    private var doneTaskCount: Int {
        tasks.filter { !$0.isDue }.count
    }

    private var roiColor: Color {
        guard let roi = stats.roi else { return Theme.muted }
        return roi >= 0 ? Theme.green : Theme.rust
    }

    private var roiBackground: Color {
        guard let roi = stats.roi else { return Theme.paper2 }
        return roi >= 0 ? Theme.greenSoft : Theme.rustSoft
    }

    private var taskChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(tasks.prefix(4)) { task in
                    taskChip(task)
                }
            }
            .padding(.vertical, 1)
        }
    }

    private func taskChip(_ task: CheckInTask) -> some View {
        Button {
            onCheckIn(task)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: task.isDue ? "circle" : "checkmark")
                    .font(.system(size: 8, weight: .bold))
                Text(task.title)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .foregroundStyle(task.isDue ? Theme.gold : Theme.muted)
            .background(
                Capsule().fill(task.isDue ? Theme.goldSoft : Color.clear)
            )
            .overlay(
                Capsule().stroke(task.isDue ? Theme.gold.opacity(0.5) : Theme.line,
                                 style: StrokeStyle(lineWidth: 1, dash: task.isDue ? [CGFloat]() : [3, 3]))
            )
        }
        .buttonStyle(.plain)
    }
}
