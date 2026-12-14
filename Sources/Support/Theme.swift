import SwiftUI

/// 账本纸与墨水的配色：和 Mini-App 预览同一套颜色，深色模式另取一档。
///
/// 全部写成只读计算属性：既跟着系统的深浅色走，也不留下共享的可变状态。
enum Theme {
    // 纸面
    static var paper: Color { .adaptive(light: "F5F1E5", dark: "0E1512") }
    static var paper2: Color { .adaptive(light: "EDE6D5", dark: "141D18") }
    static var card: Color { .adaptive(light: "FFFDF5", dark: "16211C") }
    static var card2: Color { .adaptive(light: "FBF7EA", dark: "192520") }

    // 墨水
    static var ink: Color { .adaptive(light: "12211C", dark: "EDE8D9") }
    static var ink2: Color { .adaptive(light: "33453D", dark: "C2CCBF") }
    static var muted: Color { .adaptive(light: "7B8A80", dark: "8C9C91") }
    static var line: Color { .adaptive(light: "DED7C4", dark: "2A362F") }
    static var rule: Color { .adaptive(light: "E9E2D1", dark: "1E2A24") }

    // 收益与亏损
    static var green: Color { .adaptive(light: "1B6B4B", dark: "54C08D") }
    static var greenSoft: Color { .adaptive(light: "E3EFE7", dark: "1B2A22") }
    static var rust: Color { .adaptive(light: "B23B27", dark: "E8836B") }
    static var rustSoft: Color { .adaptive(light: "F8E4DE", dark: "33211C") }
    static var gold: Color { .adaptive(light: "9A7A1E", dark: "D9B155") }
    static var goldSoft: Color { .adaptive(light: "F5EDD6", dark: "2A2414") }

    // 账本封面（总览卡）
    static var coverTop: Color { Color(hex: "1E3029") }
    static var coverBottom: Color { Color(hex: "0F1A15") }
    static var coverText: Color { Color(hex: "F2EDDD") }
    static var coverMuted: Color { Color(hex: "9FB3A6") }

    static let corner: CGFloat = 15

    static func display(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    /// 收益用绿、亏损用锈红、持平用次级墨色。
    static func pnlColor(_ value: Double) -> Color {
        if abs(value) < 0.005 { return ink2 }
        return value > 0 ? green : rust
    }
}
