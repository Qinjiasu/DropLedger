import SwiftUI

struct EntryEditorView: View {
    let projectID: UUID
    let kind: LedgerEntry.Kind

    @EnvironmentObject private var store: LedgerStore
    @Environment(\.dismiss) private var dismiss

    @State private var amountText = ""
    @State private var walletID: UUID?
    @State private var date = Date()
    @State private var note = ""
    @State private var errorText: String?

    @FocusState private var amountFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 6) {
                        Text("$")
                            .font(Theme.mono(22, weight: .semibold))
                            .foregroundStyle(Theme.muted)
                        TextField("0.00", text: $amountText)
                            .font(Theme.mono(22, weight: .semibold))
                            .keyboardType(.decimalPad)
                            .focused($amountFocused)
                    }
                } header: {
                    Text("金额 USD")
                } footer: {
                    Text("统一记 USD，方便直接算回本。一笔只记一个金额。")
                }

                Section {
                    Picker("钱包", selection: $walletID) {
                        Text("不指定钱包").tag(UUID?.none)
                        ForEach(store.wallets) { wallet in
                            Text("\(wallet.label) · \(wallet.shortAddress)").tag(Optional(wallet.id))
                        }
                    }
                } header: {
                    Text("钱包")
                }

                Section {
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                }

                Section {
                    TextField("如：Swap Gas / 领取空投", text: $note)
                } header: {
                    Text("备注（可选）")
                }

                if let errorText {
                    Section {
                        Text(errorText)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.rust)
                    }
                }
            }
            .navigationTitle(kind.actionTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(kind == .cost ? "记下成本" : "记下奖励") { save() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                amountFocused = true
            }
        }
    }

    private func save() {
        let cleaned = amountText
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: "$", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let value = Double(cleaned), value > 0 else {
            errorText = "先填一个大于 0 的金额"
            return
        }

        let entry = LedgerEntry(
            projectID: projectID,
            walletID: walletID,
            kind: kind,
            amountUSD: (value * 100).rounded() / 100,
            date: date,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        store.addEntry(entry)
        dismiss()
    }
}
