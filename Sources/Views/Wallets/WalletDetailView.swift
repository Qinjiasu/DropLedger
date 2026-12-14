import SwiftUI

struct WalletDetailView: View {
    let walletID: UUID

    @EnvironmentObject private var store: LedgerStore
    @Environment(\.dismiss) private var dismiss

    @State private var showEdit = false
    @State private var showDeleteConfirm = false

    private var wallet: TrackedWallet? { store.wallet(id: walletID) }

    var body: some View {
        Group {
            if wallet != nil {
                content
            } else {
                ContentUnavailableView(
                    "钱包已删除",
                    systemImage: "wallet.pass",
                    description: Text("它的流水仍在各项目里，只是不再归属任何钱包")
                )
            }
        }
        .navigationTitle(wallet?.label ?? "钱包")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("编辑") { showEdit = true }
                    .font(.system(size: 14, weight: .semibold))
                    .disabled(wallet == nil)
            }
        }
        .sheet(isPresented: $showEdit) {
            if let wallet {
                WalletEditorView(mode: .edit(wallet))
            }
        }
        .confirmationDialog(
            "删除钱包「\(wallet?.label ?? "")」？",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("删除钱包", role: .destructive) {
                store.deleteWallet(walletID)
                dismiss()
            }
            Button("再想想", role: .cancel) {}
        } message: {
            Text("流水会保留在各项目里，只是不再归属任何钱包。")
        }
    }

    private var content: some View {
        let stats = store.stats(forWallet: walletID)
        let entries = store.entries(forWallet: walletID)

        return List {
            Section {
                HStack(alignment: .top, spacing: 8) {
                    MetricColumn(title: "投入", value: Money.usd(stats.cost))
                    MetricColumn(title: "收回", value: Money.usd(stats.claimed))
                    MetricColumn(title: "净", value: Money.signed(stats.net),
                                 valueColor: Theme.pnlColor(stats.net), isTrailing: true)
                }
                .padding(.vertical, 2)

                if let wallet, !wallet.address.isEmpty {
                    HStack(spacing: 8) {
                        Text(wallet.address)
                            .font(Theme.mono(11))
                            .foregroundStyle(Theme.ink2)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer(minLength: 4)
                        Text(wallet.group.label)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Theme.muted)
                    }
                }
            } header: {
                Text("这个钱包的账")
            } footer: {
                Text("这里只做记账；地址是公开信息，没有任何签名能力。")
            }

            Section {
                if entries.isEmpty {
                    Text("这个钱包还没有流水")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.muted)
                } else {
                    ForEach(entries) { entry in
                        WalletEntryRow(entry: entry, projectName: projectName(for: entry))
                    }
                }
            } header: {
                Text("流水 · \(entries.count) 笔")
            }

            Section {
                Button {
                    showEdit = true
                } label: {
                    Label("编辑钱包", systemImage: "square.and.pencil")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(Theme.ink2)
                }

                Button {
                    showDeleteConfirm = true
                } label: {
                    Label("删除钱包", systemImage: "trash")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(Theme.rust)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
    }

    private func projectName(for entry: LedgerEntry) -> String {
        store.project(id: entry.projectID)?.name ?? "—"
    }
}

private struct WalletEntryRow: View {
    let entry: LedgerEntry
    let projectName: String

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(DateText.short(entry.date))
                .font(Theme.mono(11))
                .foregroundStyle(Theme.muted)
                .frame(width: 40, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text(projectName)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(entry.note.isEmpty ? entry.kind.label : entry.kind.label + " · " + entry.note)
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
