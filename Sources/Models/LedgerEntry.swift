import Foundation

/// 一笔流水：要么是花掉的 Gas / 手续费，要么是领到的奖励，金额统一记 USD。
struct LedgerEntry: Identifiable, Codable, Hashable, Sendable {
    enum Kind: String, Codable, CaseIterable, Identifiable, Sendable {
        case cost
        case claim

        var id: String { rawValue }

        var label: String {
            switch self {
            case .cost: return "Gas / 成本"
            case .claim: return "领取奖励"
            }
        }

        var actionTitle: String {
            switch self {
            case .cost: return "记 Gas / 成本"
            case .claim: return "记领取奖励"
            }
        }

        var symbol: String {
            switch self {
            case .cost: return "arrow.up.right"
            case .claim: return "arrow.down.left"
            }
        }
    }

    var id: UUID
    var projectID: UUID
    var walletID: UUID?
    var kind: Kind
    var amountUSD: Double
    var date: Date
    var note: String
    var createdAt: Date

    init(id: UUID = UUID(),
         projectID: UUID,
         walletID: UUID? = nil,
         kind: Kind,
         amountUSD: Double,
         date: Date = Date(),
         note: String = "",
         createdAt: Date = Date()) {
        self.id = id
        self.projectID = projectID
        self.walletID = walletID
        self.kind = kind
        self.amountUSD = amountUSD
        self.date = date
        self.note = note
        self.createdAt = createdAt
    }

    /// 成本记负、奖励记正，列表和 CSV 都用它。
    var signedAmount: Double {
        kind == .cost ? -abs(amountUSD) : abs(amountUSD)
    }
}
