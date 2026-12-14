import Foundation

/// 账本页的筛选条。
enum ProjectFilter: String, CaseIterable, Identifiable, Hashable {
    case all
    case active
    case tge
    case archived

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "全部"
        case .active: return "进行中"
        case .tge: return "已发币"
        case .archived: return "归档"
        }
    }

    func matches(_ project: AirdropProject) -> Bool {
        switch self {
        case .all: return true
        case .active: return project.status == .active
        case .tge: return project.status == .tge
        case .archived: return project.status == .archived
        }
    }
}

/// 钱包页的分组筛选条。
enum WalletFilter: Hashable, Identifiable {
    case all
    case group(TrackedWallet.Group)

    var id: String {
        switch self {
        case .all: return "all"
        case .group(let group): return group.rawValue
        }
    }

    var label: String {
        switch self {
        case .all: return "全部"
        case .group(let group): return group.label
        }
    }

    static let allCases: [WalletFilter] = [.all] + TrackedWallet.Group.allCases.map(WalletFilter.group)

    func matches(_ wallet: TrackedWallet) -> Bool {
        switch self {
        case .all: return true
        case .group(let group): return wallet.group == group
        }
    }
}
