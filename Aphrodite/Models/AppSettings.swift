import Foundation
import SwiftUI

enum AppThemeStyle: String, Codable, CaseIterable, Identifiable {
    case dark = "dark"
    case light = "light"
    case system = "system"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dark: return "暗夜微醺"
        case .light: return "柔雾晨光"
        case .system: return "跟随系统"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .dark: return .dark
        case .light: return .light
        case .system: return nil
        }
    }
}

enum AccentPalette: String, Codable, CaseIterable, Identifiable {
    case morandiRose = "morandiRose"
    case velvetViolet = "velvetViolet"
    case champagneGold = "champagneGold"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .morandiRose: return "莫兰迪玫瑰"
        case .velvetViolet: return "星夜紫罗兰"
        case .champagneGold: return "香槟琥珀"
        }
    }

    var primaryHex: String {
        switch self {
        case .morandiRose: return "#E58C9D"
        case .velvetViolet: return "#A78BFA"
        case .champagneGold: return "#E5B47B"
        }
    }

    var secondaryHex: String {
        switch self {
        case .morandiRose: return "#9D7CD8"
        case .velvetViolet: return "#F093B0"
        case .champagneGold: return "#D4849A"
        }
    }
}

struct AppSettings: Codable, Equatable {
    var themeStyle: AppThemeStyle = .dark
    var accentPalette: AccentPalette = .morandiRose

    // Privacy & Security
    var passcodeEnabled: Bool = false
    var passcode: String = ""
    var useBiometrics: Bool = true
    var blurOnBackground: Bool = true
    var discreetMode: Bool = false

    // Customizable Tag Libraries
    var locations: [String] = [
        "卧室", "客厅", "浴室", "酒店", "沙发", "阳台", "车内", "厨房"
    ]
    var protections: [String] = [
        "避孕套", "短效避孕药", "安全期", "体外", "无保护", "节育环"
    ]
    var positions: [String] = [
        "传教士", "后入", "女上位", "侧卧", "站立", "坐姿", "69", "前戏口爱"
    ]
    var finishLocations: [String] = [
        "避孕套内", "体内", "体外", "未射精"
    ]
    var accessories: [String] = [
        "润滑剂", "情趣道具", "情趣内衣", "香薰/音乐", "丝袜", "角色扮演", "眼罩/束缚"
    ]
    var soloAccessories: [String] = [
        "徒手", "情趣道具", "润滑剂", "香薰/音乐", "沐浴水柱"
    ]
}
