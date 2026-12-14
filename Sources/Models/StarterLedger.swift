import Foundation

/// 首次打开时的示例账本，数字与 Mini-App 预览完全一致。
enum StarterLedger {
    static func make(now: Date = Date()) -> LedgerSnapshot {
        let calendar = Calendar.current
        func daysAgo(_ days: Int) -> Date {
            calendar.date(byAdding: .day, value: -days, to: now) ?? now
        }
        func identifier(_ raw: String) -> UUID {
            UUID(uuidString: raw) ?? UUID()
        }

        let main = identifier("8D1C0F42-5A57-4E9B-9E4B-1F2A6C7D3B11")
        let alt1 = identifier("8D1C0F42-5A57-4E9B-9E4B-1F2A6C7D3B12")
        let alt2 = identifier("8D1C0F42-5A57-4E9B-9E4B-1F2A6C7D3B13")
        let test = identifier("8D1C0F42-5A57-4E9B-9E4B-1F2A6C7D3B14")

        let wallets = [
            TrackedWallet(id: main, label: "Main",
                          address: "0x234e5b7f9c1a2d8e6f30b4c7d9e1a2b3c4d5e43ab",
                          group: .main, createdAt: daysAgo(56)),
            TrackedWallet(id: alt1, label: "交互小号 1",
                          address: "0x7f1c3d9b5a2e8c4f6b0d1e3a5c7b9d2f4e6a8d02",
                          group: .alt, createdAt: daysAgo(55)),
            TrackedWallet(id: alt2, label: "交互小号 2",
                          address: "0x91b3c7d5e9f1a3b5c7d9e1f3a5b7c9d1e3f54c7e",
                          group: .alt, createdAt: daysAgo(54)),
            TrackedWallet(id: test, label: "测试钱包",
                          address: "0x0a6d4b8e2c9f1a3d5b7e9c1f3a5d7b9e1c3a9e31",
                          group: .test, createdAt: daysAgo(50))
        ]

        let tapeOut = identifier("A2B7C1D0-1111-4A11-9A11-000000000001")
        let polymarket = identifier("A2B7C1D0-1111-4A11-9A11-000000000002")
        let monad = identifier("A2B7C1D0-1111-4A11-9A11-000000000003")
        let perpCity = identifier("A2B7C1D0-1111-4A11-9A11-000000000004")
        let zora = identifier("A2B7C1D0-1111-4A11-9A11-000000000005")

        let projects = [
            AirdropProject(id: tapeOut, name: "TapeOut", chain: "X Layer", status: .tge,
                           note: "TapeCode 铸造 + 每日签到", createdAt: daysAgo(46)),
            AirdropProject(id: polymarket, name: "Polymarket", chain: "Polygon", status: .active,
                           note: "预测市场交互，手续费计入成本", createdAt: daysAgo(31)),
            AirdropProject(id: monad, name: "Monad 测试网", chain: "Monad", status: .active,
                           note: "每日 Swap / 每周跨链，等 TGE", createdAt: daysAgo(34)),
            AirdropProject(id: perpCity, name: "Perp City", chain: "Base", status: .tge,
                           note: "发币后破发，奖励不值成本", createdAt: daysAgo(58)),
            AirdropProject(id: zora, name: "Zora", chain: "Base", status: .archived,
                           note: "奖励已领完，项目归档", createdAt: daysAgo(90))
        ]

        let rows: [(UUID, UUID, LedgerEntry.Kind, Double, Int, String)] = [
            (tapeOut, main, .cost, 12.40, 46, "TapeCode 铸造 Gas"),
            (tapeOut, alt1, .cost, 11.20, 46, "TapeCode 铸造 Gas"),
            (tapeOut, alt2, .cost, 10.60, 45, "TapeCode 铸造 Gas"),
            (tapeOut, test, .cost, 12.60, 44, "TapeCode 铸造 Gas"),
            (tapeOut, main, .claim, 212.40, 9, "Tape NFT 空投领取"),
            (polymarket, main, .cost, 6.20, 30, "下单手续费"),
            (polymarket, main, .cost, 6.20, 12, "下单手续费"),
            (monad, alt1, .cost, 3.40, 33, "测试网 Swap Gas"),
            (monad, alt2, .cost, 2.80, 33, "测试网 Swap Gas"),
            (monad, test, .cost, 2.40, 20, "测试网 Swap Gas"),
            (perpCity, main, .cost, 27.30, 58, "铸造 + 交易 Gas"),
            (zora, main, .cost, 18.00, 90, "铸造 + 交互 Gas"),
            (zora, alt1, .claim, 64.20, 72, "Zora 空投领取")
        ]

        let entries = rows.enumerated().map { index, row in
            LedgerEntry(projectID: row.0,
                        walletID: row.1,
                        kind: row.2,
                        amountUSD: row.3,
                        date: daysAgo(row.4),
                        note: row.5,
                        createdAt: now.addingTimeInterval(Double(index)))
        }

        let tasks = [
            CheckInTask(projectID: tapeOut, title: "每日签到 Mint",
                        frequency: .daily, lastCheckIn: daysAgo(1), streak: 12),
            CheckInTask(projectID: tapeOut, title: "每周跨链 1 次",
                        frequency: .weekly, lastCheckIn: daysAgo(3), streak: 5),
            CheckInTask(projectID: polymarket, title: "每日下单 1 笔",
                        frequency: .daily, lastCheckIn: daysAgo(0), streak: 7),
            CheckInTask(projectID: monad, title: "每周测试网 Swap",
                        frequency: .weekly, lastCheckIn: daysAgo(9), streak: 0),
            CheckInTask(projectID: perpCity, title: "每周领取水龙头",
                        frequency: .weekly, lastCheckIn: daysAgo(10), streak: 0)
        ]

        return LedgerSnapshot(projects: projects,
                              entries: entries,
                              tasks: tasks,
                              wallets: wallets,
                              seededAt: now)
    }
}
