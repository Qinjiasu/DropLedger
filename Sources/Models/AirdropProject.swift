import Foundation

/// 一个空投项目 = 一次空投的完整成本账。
struct AirdropProject: Identifiable, Codable, Hashable, Sendable {
    enum Status: String, Codable, CaseIterable, Identifiable, Sendable {
        case active
        case tge
        case archived

        var id: String { rawValue }

        var label: String {
            switch self {
            case .active: return "进行中"
            case .tge: return "已发币"
            case .archived: return "归档"
            }
        }

        /// 归档项目不再计入回本统计。
        var countsTowardBreakeven: Bool { self != .archived }
    }

    var id: UUID
    var name: String
    var chain: String
    var status: Status
    var note: String
    var createdAt: Date

    init(id: UUID = UUID(),
         name: String,
         chain: String = ChainOption.fallback,
         status: Status = .active,
         note: String = "",
         createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.chain = chain
        self.status = status
        self.note = note
        self.createdAt = createdAt
    }
}

/// 链名只用来给自己的账本分组，不连接任何网络。
enum ChainOption {
    static let all: [String] = [
        "X Layer", "Base", "Solana", "Polygon", "BNB Chain", "Monad", "Arbitrum", "其他"
    ]

    static let fallback = "X Layer"
}
