import SwiftUI

/// 配色与尺寸严格对齐 design.json / data/视觉规范.html
enum Theme {
    static let bg = Color(hex: 0x151411)
    static let surface = Color(hex: 0x211D18)
    static let surface2 = Color(hex: 0x2C2620)
    static let ink = Color(hex: 0xF2E8D5)
    static let inkMuted = Color(hex: 0xA89B86)
    static let line = Color(hex: 0x3C342A)
    static let accent = Color(hex: 0xC8AE88)
    static let gold = Color(hex: 0x8E744C)
    static let green = Color(hex: 0x8EE4B2)
    static let paper = Color(hex: 0xF2E8D5)
    static let paper2 = Color(hex: 0xDFCEB2)
    static let inkOnPaper = Color(hex: 0x2A2520)
    static let tabBar = Color(hex: 0x151411).opacity(0.94)

    static let titleSize: CGFloat = 28
    static let bodySize: CGFloat = 15
    static let captionSize: CGFloat = 11
    static let pagePadding: CGFloat = 20
    static let gap: CGFloat = 12
    static let radius: CGFloat = 10
    static let tabBarHeight: CGFloat = 78

    static func zoneColor(_ zone: String) -> Color {
        switch zone {
        case "横": return Color(hex: 0xB88D5A)
        case "竖": return Color(hex: 0x6E9E82)
        case "撇": return Color(hex: 0x7E9CB8)
        case "捺": return Color(hex: 0xC08972)
        case "折": return Color(hex: 0xA88BB0)
        default: return accent
        }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}
