import Foundation

/// 金额一律按 USD 记账，只做显示层的格式化。
enum Money {
    private static let enUS = Locale(identifier: "en_US")

    static func plain(_ value: Double) -> String {
        value.formatted(
            .number
                .locale(enUS)
                .precision(.fractionLength(2))
        )
    }

    static func usd(_ value: Double) -> String {
        "$" + plain(value)
    }

    /// `+$212.40` / `-$104.00` / `$0.00`
    static func signed(_ value: Double) -> String {
        if abs(value) < 0.005 { return "$0.00" }
        return (value > 0 ? "+$" : "-$") + plain(abs(value))
    }

    /// `+31.2%`，没有投入时给一个破折号。
    static func roi(_ value: Double?) -> String {
        guard let value else { return "—" }
        let sign = value > 0 ? "+" : ""
        return sign + value.formatted(.number.locale(enUS).precision(.fractionLength(1))) + "%"
    }

    /// 不带百分号的整数百分比，用于进度条旁的说明文字。
    static func percent(_ value: Double) -> String {
        Int(value.rounded()).formatted(.number.locale(enUS)) + "%"
    }
}

enum DateText {
    private static var calendar: Calendar { Calendar.current }

    /// `12/14`
    static func short(_ date: Date) -> String {
        let parts = calendar.dateComponents([.month, .day], from: date)
        return String(format: "%02d/%02d", parts.month ?? 0, parts.day ?? 0)
    }

    /// `2026-12-14`
    static func day(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func today() -> String { day(Date()) }
}

enum AddressText {
    /// 完整地址缩成 `0x234e…43ab`，短地址原样返回。
    static func short(_ raw: String) -> String {
        let address = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard address.count > 12 else { return address }
        return String(address.prefix(6)) + "…" + String(address.suffix(4))
    }
}
