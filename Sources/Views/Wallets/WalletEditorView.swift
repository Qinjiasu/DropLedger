import SwiftUI

struct WalletEditorView: View {
    enum Mode {
        case create
        case edit(TrackedWallet)
    }

    let mode: Mode

    @EnvironmentObject private var store: LedgerStore
    @EnvironmentObject private var storeManager: StoreManager
    @Environment(\.dismiss) private var dismiss

    @State private var label: String
    @State private var address: String
    @State private var group: TrackedWallet.Group
    @State private var errorText: String?

    init(mode: Mode) {
        self.mode = mode
        switch mode {
        case .create:
            _label = State(initialValue: "")
            _address = State(initialValue: "")
            _group = State(initialValue: .main)
        case .edit(let wallet):
            _label = State(initialValue: wallet.label)
            _address = State(initialValue: wallet.address)
            _group = State(initialValue: wallet.group)
        }
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("如：Main / 交互小号 3", text: $label)
                } header: {
                    Text("标签")
                }

                Section {
                    TextField("0x… 或 Solana 地址", text: $address)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                } header: {
                    Text("公开地址")
                } footer: {
                    Text("可粘贴完整地址，列表里会自动缩成 0x234e…43ab。只填公开地址，永远不要填私钥或助记词。")
                }

                Section {
                    Picker("分组", selection: $group) {
                        ForEach(TrackedWallet.Group.allCases) { item in
                            Text(item.label).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("分组")
                }

                if let errorText {
                    Section {
                        Text(errorText)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.rust)
                    }
                }
            }
            .navigationTitle(isEditing ? "编辑钱包" : "添加钱包")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let trimmedLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLabel.isEmpty else {
            errorText = "给钱包起个标签"
            return
        }
        let trimmedAddress = address.trimmingCharacters(in: .whitespacesAndNewlines)

        switch mode {
        case .create:
            guard store.canAddWallet(isPro: storeManager.isPro) else {
                errorText = "免费版最多 \(LedgerLimits.freeWallets) 个钱包，解锁 Pro 后不限"
                return
            }
            store.addWallet(label: trimmedLabel, address: trimmedAddress, group: group)
        case .edit(let wallet):
            var updated = wallet
            updated.label = trimmedLabel
            updated.address = trimmedAddress
            updated.group = group
            store.updateWallet(updated)
        }

        dismiss()
    }
}
