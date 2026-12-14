import SwiftUI

struct LedgerView: View {
    @EnvironmentObject private var store: LedgerStore
    @EnvironmentObject private var storeManager: StoreManager

    @State private var path: [LedgerRoute] = []
    @State private var filter: ProjectFilter = .all
    @State private var showNewProject = false
    @State private var showPaywall = false
    @State private var paywallReason = ""

    private var stats: LedgerStats { store.overallStats }
    private var visibleProjects: [AirdropProject] { store.sortedProjects(matching: filter) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SummaryCoverView(stats: stats, projectCount: store.projects.count)

                    BreakevenStripView(
                        stats: stats,
                        isPro: storeManager.isPro,
                        onOpen: { path.append(.breakeven) },
                        onUnlock: { openPaywall("回本分析是 Pro 功能") }
                    )

                    filterBar
                    projectList
                    DashedAddButton(title: "新建空投项目") { startNewProject() }
                    QuietFooter()
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationTitle("DropLedger")
            .navigationDestination(for: LedgerRoute.self) { route in
                LedgerRouteView(route: route)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        startNewProject()
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("新建空投项目")
                }
            }
            .sheet(isPresented: $showNewProject) {
                ProjectEditorView(mode: .create)
            }
            .sheet(isPresented: $showPaywall) {
                ProPaywallView(reason: paywallReason)
            }
        }
    }

    // MARK: - 筛选条

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(ProjectFilter.allCases) { item in
                    FilterChip(
                        title: item.label,
                        count: store.projectCount(for: item),
                        isOn: filter == item
                    ) {
                        filter = item
                    }
                }
            }
            .padding(.vertical, 1)
        }
    }

    // MARK: - 项目列表

    @ViewBuilder
    private var projectList: some View {
        if store.projects.isEmpty {
            emptyState(
                title: "账本还是空的",
                detail: "记下第一笔 Gas，才开始有回本账可算"
            )
        } else if visibleProjects.isEmpty {
            emptyState(
                title: "这个分组里没有项目",
                detail: "换个筛选看看"
            )
        } else {
            VStack(spacing: 12) {
                ForEach(visibleProjects) { project in
                    ProjectCardView(
                        project: project,
                        stats: store.stats(forProject: project.id),
                        tasks: store.tasks(forProject: project.id),
                        onOpen: { path.append(.project(project.id)) },
                        onCheckIn: { task in store.checkIn(task.id) }
                    )
                }
            }
        }
    }

    private func emptyState(title: String, detail: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.ink2)
            Text(detail)
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .padding(.horizontal, 18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Theme.line, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
        )
    }

    // MARK: - 新建 / 付费墙

    private func startNewProject() {
        if store.canAddProject(isPro: storeManager.isPro) {
            showNewProject = true
        } else {
            openPaywall("免费版最多 \(LedgerLimits.freeProjects) 个项目")
        }
    }

    private func openPaywall(_ reason: String) {
        paywallReason = reason
        showPaywall = true
    }
}
