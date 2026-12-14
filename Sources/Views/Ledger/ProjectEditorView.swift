import SwiftUI

struct ProjectEditorView: View {
    enum Mode {
        case create
        case edit(AirdropProject)
    }

    let mode: Mode

    @EnvironmentObject private var store: LedgerStore
    @EnvironmentObject private var storeManager: StoreManager
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var chain: String
    @State private var status: AirdropProject.Status
    @State private var note: String
    @State private var errorText: String?

    init(mode: Mode) {
        self.mode = mode
        switch mode {
        case .create:
            _name = State(initialValue: "")
            _chain = State(initialValue: ChainOption.fallback)
            _status = State(initialValue: .active)
            _note = State(initialValue: "")
        case .edit(let project):
            _name = State(initialValue: project.name)
            _chain = State(initialValue: project.chain)
            _status = State(initialValue: project.status)
            _note = State(initialValue: project.note)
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
                    TextField("如：TapeOut / Monad / MegaETH", text: $name)
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("项目名")
                }

                Section {
                    Picker("链", selection: $chain) {
                        ForEach(chainOptions, id: \.self) { option in
                            Text(option).tag(option)
                        }
                    }
                } header: {
                    Text("链")
                }

                Section {
                    Picker("状态", selection: $status) {
                        ForEach(AirdropProject.Status.allCases) { item in
                            Text(item.label).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("状态")
                }

                Section {
                    TextField("如：每日 Swap + 每周跨链", text: $note, axis: .vertical)
                        .lineLimit(1...3)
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
            .navigationTitle(isEditing ? "编辑项目" : "新建项目")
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

    /// 已有项目用过的自定义链名也要能留在列表里。
    private var chainOptions: [String] {
        var options = ChainOption.all
        if !options.contains(chain), !chain.isEmpty {
            options.insert(chain, at: 0)
        }
        return options
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorText = "先给项目起个名字"
            return
        }

        switch mode {
        case .create:
            guard store.canAddProject(isPro: storeManager.isPro) else {
                errorText = "免费版最多 \(LedgerLimits.freeProjects) 个项目，解锁 Pro 后不限"
                return
            }
            store.addProject(name: trimmedName,
                             chain: chain,
                             status: status,
                             note: note.trimmingCharacters(in: .whitespacesAndNewlines))
        case .edit(let project):
            var updated = project
            updated.name = trimmedName
            updated.chain = chain
            updated.status = status
            updated.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
            store.updateProject(updated)
        }

        dismiss()
    }
}
