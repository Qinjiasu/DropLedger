import Foundation

/// 把整本账导成 CSV：Excel / Numbers 双击就能打开的 UTF-8 带 BOM 文件。
enum CSVExporter {
    static func makeCSV(projects: [AirdropProject],
                        entries: [LedgerEntry],
                        wallets: [TrackedWallet]) -> String {
        let walletNames = Dictionary(uniqueKeysWithValues: wallets.map { ($0.id, $0.label) })
        let projectNames = Dictionary(uniqueKeysWithValues: projects.map { ($0.id, $0) })

        var rows: [[String]] = [
            ["项目", "链", "状态", "日期", "类型", "钱包", "金额(USD)", "备注"]
        ]

        let sortedEntries = entries.sorted { lhs, rhs in
            if lhs.date != rhs.date { return lhs.date < rhs.date }
            return lhs.createdAt < rhs.createdAt
        }

        for entry in sortedEntries {
            let project = projectNames[entry.projectID]
            rows.append([
                project?.name ?? "—",
                project?.chain ?? "",
                project?.status.label ?? "",
                DateText.day(entry.date),
                entry.kind.label,
                entry.walletID.flatMap { walletNames[$0] } ?? "未指定",
                (entry.kind == .cost ? "-" : "") + Money.plain(abs(entry.amountUSD)),
                entry.note
            ])
        }

        var totalCost = 0.0
        var totalClaim = 0.0
        for entry in entries {
            switch entry.kind {
            case .cost: totalCost += abs(entry.amountUSD)
            case .claim: totalClaim += abs(entry.amountUSD)
            }
        }

        rows.append([])
        rows.append(["合计", "", "", "", "投入", "", "-" + Money.plain(totalCost), ""])
        rows.append(["合计", "", "", "", "奖励", "", Money.plain(totalClaim), ""])
        rows.append(["合计", "", "", "", "净收益", "", Money.signed(totalClaim - totalCost), ""])

        let body = rows.map { row in
            row.map { field in
                "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
            }
            .joined(separator: ",")
        }
        .joined(separator: "\r\n")

        // BOM：让 Excel 按 UTF-8 打开，中文不乱码。
        return "\u{FEFF}" + body
    }

    /// 写到临时目录，交给系统分享面板。
    static func writeFile(projects: [AirdropProject],
                          entries: [LedgerEntry],
                          wallets: [TrackedWallet]) -> URL? {
        let csv = makeCSV(projects: projects, entries: entries, wallets: wallets)
        guard let data = csv.data(using: .utf8) else { return nil }

        let fileName = "DropLedger-账本-\(DateText.today()).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
