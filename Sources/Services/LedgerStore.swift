import Combine
import Foundation

/// 账本存在本机 `UserDefaults` 里的一份 JSON，不出手机、不需要账号。
@MainActor
final class LedgerStore: ObservableObject {
    @Published private(set) var projects: [AirdropProject] = []
    @Published private(set) var entries: [LedgerEntry] = []
    @Published private(set) var tasks: [CheckInTask] = []
    @Published private(set) var wallets: [TrackedWallet] = []

    private let defaults: UserDefaults
    private static let storageKey = "dropledger.ledger.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let stored = Self.load(from: defaults) {
            apply(stored)
        } else {
            apply(StarterLedger.make())
            persist()
        }
    }

    // MARK: - 读取

    var snapshot: LedgerSnapshot {
        LedgerSnapshot(projects: projects, entries: entries, tasks: tasks, wallets: wallets, seededAt: nil)
    }

    var recordCount: Int {
        projects.count + entries.count + tasks.count + wallets.count
    }

    func project(id: UUID) -> AirdropProject? {
        projects.first { $0.id == id }
    }

    func wallet(id: UUID) -> TrackedWallet? {
        wallets.first { $0.id == id }
    }

    /// 进行中 → 已发币 → 归档，同状态内新项目在前。
    func sortedProjects(matching filter: ProjectFilter = .all) -> [AirdropProject] {
        projects
            .filter { filter.matches($0) }
            .sorted { lhs, rhs in
                let left = Self.statusRank(lhs.status)
                let right = Self.statusRank(rhs.status)
                if left != right { return left < right }
                return lhs.createdAt > rhs.createdAt
            }
    }

    func projectCount(for filter: ProjectFilter) -> Int {
        switch filter {
        case .all: return projects.count
        default: return projects.filter { filter.matches($0) }.count
        }
    }

    func entries(forProject projectID: UUID) -> [LedgerEntry] {
        entries
            .filter { $0.projectID == projectID }
            .sorted { lhs, rhs in
                if lhs.date != rhs.date { return lhs.date > rhs.date }
                return lhs.createdAt > rhs.createdAt
            }
    }

    func entries(forWallet walletID: UUID) -> [LedgerEntry] {
        entries
            .filter { $0.walletID == walletID }
            .sorted { lhs, rhs in
                if lhs.date != rhs.date { return lhs.date > rhs.date }
                return lhs.createdAt > rhs.createdAt
            }
    }

    /// 到期没打的排前面，其余按创建顺序。
    func tasks(forProject projectID: UUID) -> [CheckInTask] {
        tasks
            .filter { $0.projectID == projectID }
            .sorted { lhs, rhs in
                if lhs.isDue != rhs.isDue { return lhs.isDue }
                return lhs.createdAt < rhs.createdAt
            }
    }

    func dueTaskCount(forProject projectID: UUID) -> Int {
        tasks(forProject: projectID).filter(\.isDue).count
    }

    func walletProjects(_ walletID: UUID) -> [AirdropProject] {
        var seen = Set<UUID>()
        var result: [AirdropProject] = []
        for entry in entries where entry.walletID == walletID {
            guard seen.insert(entry.projectID).inserted else { continue }
            if let project = project(id: entry.projectID) {
                result.append(project)
            }
        }
        return result.sorted { $0.createdAt < $1.createdAt }
    }

    func sortedWallets(matching filter: WalletFilter = .all) -> [TrackedWallet] {
        wallets
            .filter { filter.matches($0) }
            .sorted { $0.createdAt < $1.createdAt }
    }

    func walletCount(for filter: WalletFilter) -> Int {
        wallets.filter { filter.matches($0) }.count
    }

    // MARK: - 计算

    func stats(forProject projectID: UUID) -> ProjectStats {
        var stats = ProjectStats()
        for entry in entries where entry.projectID == projectID {
            switch entry.kind {
            case .cost: stats.cost += abs(entry.amountUSD)
            case .claim: stats.claimed += abs(entry.amountUSD)
            }
        }
        return stats
    }

    func stats(forWallet walletID: UUID) -> WalletStats {
        var stats = WalletStats()
        for entry in entries where entry.walletID == walletID {
            switch entry.kind {
            case .cost: stats.cost += abs(entry.amountUSD)
            case .claim: stats.claimed += abs(entry.amountUSD)
            }
        }
        return stats
    }

    var overallStats: LedgerStats {
        var total = LedgerStats()
        total.projectCount = projects.count

        for project in projects {
            let item = stats(forProject: project.id)
            total.cost += item.cost
            total.claimed += item.claimed
            guard project.status.countsTowardBreakeven else { continue }
            total.liveCount += 1
            if item.isBack {
                total.backCount += 1
            } else {
                total.gap += item.gap
            }
        }
        return total
    }

    /// 回本分析：进行中的项目按差距从大到小，已回本的排最后。
    func breakevenRows() -> [BreakevenItem] {
        projects
            .filter { $0.status.countsTowardBreakeven }
            .map { BreakevenItem(project: $0, stats: stats(forProject: $0.id)) }
            .sorted { lhs, rhs in
                if lhs.stats.isBack != rhs.stats.isBack { return !lhs.stats.isBack }
                return lhs.stats.gap > rhs.stats.gap
            }
    }

    // MARK: - 校验额度

    func canAddProject(isPro: Bool) -> Bool {
        isPro || projects.count < LedgerLimits.freeProjects
    }

    func canAddWallet(isPro: Bool) -> Bool {
        isPro || wallets.count < LedgerLimits.freeWallets
    }

    // MARK: - 写入：项目

    @discardableResult
    func addProject(name: String, chain: String, status: AirdropProject.Status, note: String) -> AirdropProject {
        let project = AirdropProject(name: name, chain: chain, status: status, note: note)
        projects.append(project)
        persist()
        return project
    }

    func updateProject(_ project: AirdropProject) {
        guard let index = projects.firstIndex(where: { $0.id == project.id }) else { return }
        projects[index] = project
        persist()
    }

    func setStatus(_ status: AirdropProject.Status, for projectID: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].status = status
        persist()
    }

    /// 删项目时把它的流水与打卡任务一起删掉。
    func deleteProject(_ projectID: UUID) {
        entries.removeAll { $0.projectID == projectID }
        tasks.removeAll { $0.projectID == projectID }
        projects.removeAll { $0.id == projectID }
        persist()
    }

    // MARK: - 写入：流水

    func addEntry(_ entry: LedgerEntry) {
        entries.append(entry)
        persist()
    }

    func deleteEntry(_ entryID: UUID) {
        entries.removeAll { $0.id == entryID }
        persist()
    }

    // MARK: - 写入：打卡

    func addTask(projectID: UUID, title: String, frequency: CheckInTask.Frequency) {
        tasks.append(CheckInTask(projectID: projectID, title: title, frequency: frequency))
        persist()
    }

    func checkIn(_ taskID: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        guard tasks[index].isDue else { return }
        tasks[index] = tasks[index].checkedIn()
        persist()
    }

    func deleteTask(_ taskID: UUID) {
        tasks.removeAll { $0.id == taskID }
        persist()
    }

    // MARK: - 写入：钱包

    @discardableResult
    func addWallet(label: String, address: String, group: TrackedWallet.Group) -> TrackedWallet {
        let wallet = TrackedWallet(label: label, address: address, group: group)
        wallets.append(wallet)
        persist()
        return wallet
    }

    func updateWallet(_ wallet: TrackedWallet) {
        guard let index = wallets.firstIndex(where: { $0.id == wallet.id }) else { return }
        wallets[index] = wallet
        persist()
    }

    /// 删钱包不删流水，只把这些流水改成「未指定钱包」。
    func deleteWallet(_ walletID: UUID) {
        for index in entries.indices where entries[index].walletID == walletID {
            entries[index].walletID = nil
        }
        wallets.removeAll { $0.id == walletID }
        persist()
    }

    // MARK: - 整本账

    func resetToStarter() {
        apply(StarterLedger.make())
        persist()
    }

    func clearAll() {
        apply(.empty)
        persist()
    }

    // MARK: - 存档

    private func apply(_ snapshot: LedgerSnapshot) {
        projects = snapshot.projects
        entries = snapshot.entries
        tasks = snapshot.tasks
        wallets = snapshot.wallets
    }

    private func persist() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }

    private static func load(from defaults: UserDefaults) -> LedgerSnapshot? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(LedgerSnapshot.self, from: data)
    }

    private static func statusRank(_ status: AirdropProject.Status) -> Int {
        switch status {
        case .active: return 0
        case .tge: return 1
        case .archived: return 2
        }
    }
}
