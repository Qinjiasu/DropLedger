import Foundation

/// 钱包花名册：只有自己写的标签和公开地址，没有私钥，也不连接任何钱包。
struct TrackedWallet: Identifiable, Codable, Hashable, Sendable {
    enum Group: String, Codable, CaseIterable, Identifiable, Sendable {
        case main = "主力"
        case alt = "小号"
        case test = "测试"

        var id: String { rawValue }
        var label: String { rawValue }
    }

    var id: UUID
    var label: String
    var address: String
    var group: Group
    var createdAt: Date

    init(id: UUID = UUID(),
         label: String,
         address: String = "",
         group: Group = .main,
         createdAt: Date = Date()) {
        self.id = id
        self.label = label
        self.address = address
        self.group = group
        self.createdAt = createdAt
    }

    var shortAddress: String { AddressText.short(address) }
}

/// 免费额度的唯一出处，放在 MainActor 之外。
enum LedgerLimits {
    static let freeProjects = 2
    static let freeWallets = 3
}
