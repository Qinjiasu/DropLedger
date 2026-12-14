import SwiftUI

struct ProjectDetailView: View {
    let projectID: UUID

    @EnvironmentObject private var store: LedgerStore
    @Environment(\.dismiss) private var dismiss

    @State private var entryKind: LedgerEntry.Kind?
    @State private var showEdit = false
    @State private var showNewTask = false
    @State private var showDeleteConfirm = false

    private var project: AirdropProject? { store.project(id: projectID) }

    var body: some View {
        Group {
            if let project {
                content(project)
            } else {
                ContentUnavailableView(
                    "项目已删除",
                    systemImage: "trash",
                    description: Text("这个项目的流水与打卡任务已经一起删掉了")
                )
            }
        }
        .navigationTitle(project?.name ?? "项目")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("编辑") { showEdit = true }
                    .font(.system(size: 14, weight: .semibold))
                    .disabled(project == nil)
            }
        }
        .sheet(isPresented: $showEdit) {
            if let project {
                ProjectEditorView(mode: .edit(project))
            }
        }
        .sheet(item: $entryKind) { kind in
            EntryEditorView(projectID: projectID, kind: kind)
        }
        .sheet(isPresented: $showNewTask) {
            TaskEditorView(projectID: projectID)
        }
        .confirmationDialog(
            "删除「\(project?.name ?? "")」？",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("删除项目", role: .destructive) {
                store.deleteProject(projectID)
                dismiss()
            }
            Button("再想想", role: .cancel) {}
        } message: {
            Text("它的流水与打卡任务会一起删掉，不能恢复。")
        }
    }

    // MARK: - 内容

    private func content(_ project: AirdropProject) -> some View {
        let stats = store.stats(forProject: projectID)
        let entries = store.entries(forProject: projectID)
        let tasks = store.tasks(forProject: projectID)

        return List {
            totalsSection(project: project, stats: stats)
            statusSection(project: project)
            entriesSection(entries)
            tasksSection(tasks)
            editSection()
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
    }

    private func totalsSection(project: AirdropProject, stats: ProjectStats) -> some View {
        Section {
            HStack(alignment: .top, spacing: 8) {
                MetricColumn(title: "投入", value: Money.usd(stats.cost))
                MetricColumn(title: "奖励", value: Money.usd(stats.claimed))
                MetricColumn(title: "净", value: Money.signed(stats.net),
                             valueColor: Theme.pnlColor(stats.net), isTrailing: true)
            }
            .padding(.vertical, 2)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("ROI")
                        .font(Theme.mono(10))
                        .foregroundStyle(Theme.muted)
                    Text(Money.roi(stats.roi))
                        .font(Theme.mono(12, weight: .semibold))
                        .foregroundStyle(Theme.pnlColor(stats.net))
                    Spacer(minLength: 6)
                    if stats.isBack {
                        Text("已回本")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(Theme.green)
                    } else {
                        Text("还差 \(Money.usd(stats.gap)) 回本")
                            .font(.system(size: 11.5))
                            .foregroundStyle(Theme.rust)
                    }
                }

                if !project.note.isEmpty {
                    Text(project.note)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.muted)
                }
            }
        } header: {
            Text(project.chain + " · " + DateText.day(project.createdAt) + " 建账")
        }
    }

    private func statusSection(project: AirdropProject) -> some View {
        Section {
            Picker(
                "状态",
                selection: Binding(
                    get: { project.status },
                    set: { store.setStatus($0, for: projectID) }
                )
            ) {
                ForEach(AirdropProject.Status.allCases) { status in
                    Text(status.label).tag(status)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        } header: {
            Text("项目状态")
        }
    }

    private func entriesSection(_ entries: [LedgerEntry]) -> some View {
        Section {
            if entries.isEmpty {
                Text("还没有流水，下面记第一笔")
                    .font(.system(size: 12.5))
                    .foregroundStyle(Theme.muted)
            } else {
                ForEach(entries) { entry in
                    EntryRow(entry: entry, walletLabel: walletLabel(for: entry))
                        .swipeActions {
                            Button(role: .destructive) {
                                store.deleteEntry(entry.id)
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                }
            }

            HStack(spacing: 8) {
                entryButton(kind: .cost)
                entryButton(kind: .claim)
            }
            .padding(.vertical, 2)
        } header: {
            Text("流水 · \(entries.count) 笔")
        }
    }

    private func tasksSection(_ tasks: [CheckInTask]) -> some View {
        Section {
            if tasks.isEmpty {
                Text("还没有打卡任务")
                    .font(.system(size: 12.5))
                    .foregroundStyle(Theme.muted)
            } else {
                ForEach(tasks) { task in
                    TaskRow(task: task) { store.checkIn(task.id) }
                        .swipeActions {
                            Button(role: .destructive) {
                                store.deleteTask(task.id)
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                }
            }

            Button {
                showNewTask = true
            } label: {
                Label("新增打卡任务", systemImage: "plus.circle")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
            }
        } header: {
            Text("打卡任务 · \(tasks.count)")
        }
    }

    private func editSection() -> some View {
        Section {
            Button {
                showEdit = true
            } label: {
                Label("编辑项目", systemImage: "square.and.pencil")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.ink2)
            }

            Button {
                showDeleteConfirm = true
            } label: {
                Label("删除项目", systemImage: "trash")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.rust)
            }
        }
    }

    private func entryButton(kind: LedgerEntry.Kind) -> some View {
        Button {
            entryKind = kind
        } label: {
            Text(kind.actionTitle)
                .font(.system(size: 12.5, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .foregroundStyle(kind == .cost ? Theme.rust : Theme.green)
                .background(
                    RoundedRectangle(cornerRadius: 9)
                        .fill(kind == .cost ? Theme.rustSoft : Theme.greenSoft)
                )
        }
        .buttonStyle(.plain)
    }

    private func walletLabel(for entry: LedgerEntry) -> String {
        guard let walletID = entry.walletID else { return "未指定钱包" }
        return store.wallet(id: walletID)?.label ?? "已删除的钱包"
    }
}

// MARK: - 行

private struct EntryRow: View {
    let entry: LedgerEntry
    let walletLabel: String

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(DateText.short(entry.date))
                .font(Theme.mono(11))
                .foregroundStyle(Theme.muted)
                .frame(width: 40, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.kind.label)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text(entry.note.isEmpty ? walletLabel : walletLabel + " · " + entry.note)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            Text((entry.kind == .cost ? "-$" : "+$") + Money.plain(abs(entry.amountUSD)))
                .font(Theme.mono(12.5, weight: .semibold))
                .foregroundStyle(entry.kind == .cost ? Theme.rust : Theme.green)
        }
        .padding(.vertical, 2)
    }
}

private struct TaskRow: View {
    let task: CheckInTask
    var onCheckIn: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(task.title)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Text(task.frequency.label)
                        .font(.system(size: 9.5, weight: .semibold))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .foregroundStyle(Theme.ink2)
                        .background(RoundedRectangle(cornerRadius: 3).fill(Theme.paper2))
                }
                Text(task.detailText)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.muted)
            }

            Spacer(minLength: 6)

            Button(action: onCheckIn) {
                Text(task.isDue ? "打卡" : "已打")
                    .font(.system(size: 11.5, weight: .semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .foregroundStyle(task.isDue ? Theme.gold : Theme.muted)
                    .background(
                        Capsule().fill(task.isDue ? Theme.goldSoft : Color.clear)
                    )
                    .overlay(
                        Capsule().stroke(task.isDue ? Theme.gold.opacity(0.5) : Theme.line, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .disabled(!task.isDue)
        }
        .padding(.vertical, 2)
    }
}
