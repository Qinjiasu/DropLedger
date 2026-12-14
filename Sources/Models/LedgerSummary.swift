import Foundation

/// 记在本地的一份完整账本；存档、清空、恢复示例都走它。
struct LedgerSnapshot: Codable, Sendable {
    var projects: [AirdropProject]
    var entries: [LedgerEntry]
    var tasks: [CheckInTask]
    var wallets: [TrackedWallet]
    var seededAt: Date?

    static let empty = LedgerSnapshot(projects: [], entries: [], tasks: [], wallets: [], seededAt: nil)
}

/// 单个项目的账：投入、收回、净收益、回本差多少。
struct ProjectStats: Sendable {
    var cost: Double = 0
    var claimed: Double = 0

    var net: Double { claimed - cost }

    /// 没有投入时没有 ROI 可言。
    var roi: Double? {
        guard cost > 0 else { return nil }
        return net / cost * 100
    }

    /// 回本 = 已领奖励 ≥ 投入。
    var isBack: Bool { cost > 0 && claimed >= cost }

    var gap: Double { max(0, cost - claimed) }

    /// 奖励 / 投入，用于进度条。
    var recoveryPercent: Double {
        guard cost > 0 else { return claimed > 0 ? 100 : 0 }
        return min(100, claimed / cost * 100)
    }
}

/// 整本账的合计。
struct LedgerStats: Sendable {
    var cost: Double = 0
    var claimed: Double = 0
    var projectCount: Int = 0
    var liveCount: Int = 0
    var backCount: Int = 0
    var gap: Double = 0

    var net: Double { claimed - cost }

    var roi: Double? {
        guard cost > 0 else { return nil }
        return net / cost * 100
    }

    var breakevenPercent: Double {
        guard liveCount > 0 else { return 0 }
        return Double(backCount) / Double(liveCount) * 100
    }
}

/// 钱包的账：和项目同一套算法，只是按钱包归集。
typealias WalletStats = ProjectStats

/// 回本分析里的一行：项目 + 它的账。
struct BreakevenItem: Identifiable, Sendable {
    let project: AirdropProject
    let stats: ProjectStats

    var id: UUID { project.id }
}
