import SwiftUI

struct TaskEditorView: View {
    let projectID: UUID

    @EnvironmentObject private var store: LedgerStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var frequency: CheckInTask.Frequency = .daily
    @State private var errorText: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("如：每日签到 / 每周跨链", text: $title)
                } header: {
                    Text("任务名")
                }

                Section {
                    Picker("频率", selection: $frequency) {
                        ForEach(CheckInTask.Frequency.allCases) { item in
                            Text(item.label).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("频率")
                } footer: {
                    Text("每日 / 每周到期后会在项目卡上亮起来；一次性任务打一次就算完成。")
                }

                if let errorText {
                    Section {
                        Text(errorText)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.rust)
                    }
                }
            }
            .navigationTitle("新增打卡任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("添加") { save() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorText = "先给任务起个名字"
            return
        }
        store.addTask(projectID: projectID, title: trimmed, frequency: frequency)
        dismiss()
    }
}
