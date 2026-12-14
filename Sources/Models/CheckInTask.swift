import Foundation

/// 打卡任务：每日 / 每周 / 一次性。只在本地算到期，不发通知、不联网。
struct CheckInTask: Identifiable, Codable, Hashable, Sendable {
    enum Frequency: String, Codable, CaseIterable, Identifiable, Sendable {
        case daily
        case weekly
        case once

        var id: String { rawValue }

        var label: String {
            switch self {
            case .daily: return "每日"
            case .weekly: return "每周"
            case .once: return "一次性"
            }
        }

        /// 到期窗口（天）。一次性任务没有窗口。
        var windowDays: Int? {
            switch self {
            case .daily: return 1
            case .weekly: return 7
            case .once: return nil
            }
        }
    }

    var id: UUID
    var projectID: UUID
    var title: String
    var frequency: Frequency
    var lastCheckIn: Date?
    var streak: Int
    var createdAt: Date

    init(id: UUID = UUID(),
         projectID: UUID,
         title: String,
         frequency: Frequency = .daily,
         lastCheckIn: Date? = nil,
         streak: Int = 0,
         createdAt: Date = Date()) {
        self.id = id
        self.projectID = projectID
        self.title = title
        self.frequency = frequency
        self.lastCheckIn = lastCheckIn
        self.streak = streak
        self.createdAt = createdAt
    }

    var isDone: Bool { !isDue }

    /// 到期该打卡了没有。
    var isDue: Bool {
        guard let lastCheckIn else { return true }
        guard let window = frequency.windowDays else { return false }
        let calendar = Calendar.current
        let last = calendar.startOfDay(for: lastCheckIn)
        let today = calendar.startOfDay(for: Date())
        let days = calendar.dateComponents([.day], from: last, to: today).day ?? window
        return days >= window
    }

    var detailText: String {
        guard let lastCheckIn else { return "从未打卡" }
        var text = "上次 " + DateText.short(lastCheckIn)
        if streak > 0 { text += " · 连续 \(streak)" }
        return text
    }

    /// 打卡后返回新的任务，连续次数按窗口是否接得上决定。
    func checkedIn(on date: Date = Date()) -> CheckInTask {
        var next = self
        let calendar = Calendar.current
        var gap = Int.max
        if let lastCheckIn {
            let last = calendar.startOfDay(for: lastCheckIn)
            let today = calendar.startOfDay(for: date)
            gap = calendar.dateComponents([.day], from: last, to: today).day ?? Int.max
        }
        if let window = frequency.windowDays {
            next.streak = gap <= window ? streak + 1 : 1
        } else {
            next.streak = max(streak, 0) + 1
        }
        next.lastCheckIn = date
        return next
    }
}
