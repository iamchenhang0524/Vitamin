import Foundation
import SwiftUI

// MARK: - Supplement Category

/// 维生素/补剂分类
enum SupplementCategory: String, Codable, CaseIterable, Identifiable {
    case vitamin = "维生素"
    case mineral = "矿物质"
    case herbal = "草本"
    case other = "其他补剂"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .vitamin: "pills.fill"
        case .mineral: "bolt.fill"
        case .herbal: "leaf.fill"
        case .other: "circle.hexagongrid.fill"
        }
    }
}

// MARK: - Suggested Time

/// 推荐服用时间
enum SuggestedTime: String, Codable, CaseIterable, Identifiable {
    case any = "任意时间"
    case afterBreakfast = "早餐后"
    case afterLunch = "午餐后"
    case afterDinner = "晚餐后"
    case beforeBed = "睡前"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .any: "clock"
        case .afterBreakfast: "sunrise.fill"
        case .afterLunch: "sun.max.fill"
        case .afterDinner: "sunset.fill"
        case .beforeBed: "moon.stars.fill"
        }
    }

    /// 默认提醒时间 (小时, 分钟)
    var defaultReminderTime: (hour: Int, minute: Int) {
        switch self {
        case .any: (9, 0)
        case .afterBreakfast: (8, 30)
        case .afterLunch: (13, 0)
        case .afterDinner: (19, 0)
        case .beforeBed: (22, 0)
        }
    }
}

// MARK: - Supplement Day Status

/// 单个补剂在某一天的状态
enum SupplementDayStatus {
    case notStarted   // 未开始
    case inProgress   // 部分完成
    case completed    // 已完成
    case exceeded     // 超额完成

    var systemImage: String {
        switch self {
        case .notStarted: "circle"
        case .inProgress: "circle.lefthalf.filled"
        case .completed: "checkmark.circle.fill"
        case .exceeded: "checkmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .notStarted: .secondary
        case .inProgress: .orange
        case .completed: .green
        case .exceeded: .green
        }
    }
}

extension SupplementCategory {
    var color: Color {
        switch self {
        case .vitamin: .orange
        case .mineral: .blue
        case .herbal: .green
        case .other: .purple
        }
    }
}

// MARK: - Daily Overall Status

/// 某一天整体完成状态
enum DailyOverallStatus {
    case noPlan       // 无计划（当天没有活跃补剂）
    case completed    // 全部完成
    case partial      // 部分完成
    case missed       // 全部未完成

    var description: String {
        switch self {
        case .noPlan: "无计划"
        case .completed: "全部完成"
        case .partial: "部分完成"
        case .missed: "未完成"
        }
    }

    var systemImage: String {
        switch self {
        case .noPlan: "minus"
        case .completed: "checkmark"
        case .partial: "circle.lefthalf.filled"
        case .missed: "xmark"
        }
    }
}
