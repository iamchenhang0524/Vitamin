import Foundation
import SwiftData

// MARK: - ReminderTime Model

/// 提醒时间 — 只存储时、分，与特定 Supplement 关联
@Model
final class ReminderTime {
    var id: UUID
    var hour: Int
    var minute: Int
    var supplement: Supplement?

    init(hour: Int, minute: Int) {
        self.id = UUID()
        self.hour = hour
        self.minute = minute
    }

}

// MARK: - Supplement Model

/// 维生素/补剂
@Model
final class Supplement {
    // MARK: - Stored Properties
    var id: UUID
    var name: String
    var categoryRaw: String        // SupplementCategory.rawValue
    var dosage: String             // e.g. "1000mg", "2000IU"
    var dailyTargetCount: Int      // 每日目标服用次数
    var suggestedTimeRaw: String   // SuggestedTime.rawValue
    var notes: String
    var reminderEnabled: Bool
    @Relationship(deleteRule: .cascade) var reminderTimes: [ReminderTime]?
    @Relationship(deleteRule: .cascade, inverse: \IntakeRecord.supplement) var intakeRecords: [IntakeRecord]?
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    var sortOrder: Int             // 用于自定义排序

    // MARK: - Computed Properties (for Enum bridging)

    var category: SupplementCategory {
        get { SupplementCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var suggestedTime: SuggestedTime {
        get { SuggestedTime(rawValue: suggestedTimeRaw) ?? .any }
        set { suggestedTimeRaw = newValue.rawValue }
    }

    // MARK: - Initializer

    init(
        name: String,
        category: SupplementCategory = .other,
        dosage: String = "",
        dailyTargetCount: Int = 1,
        suggestedTime: SuggestedTime = .any,
        notes: String = "",
        reminderEnabled: Bool = false,
        reminderTimes: [ReminderTime] = [],
        sortOrder: Int = 0
    ) {
        self.id = UUID()
        self.name = name
        self.categoryRaw = category.rawValue
        self.dosage = dosage
        self.dailyTargetCount = max(1, dailyTargetCount)
        self.suggestedTimeRaw = suggestedTime.rawValue
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderTimes = reminderTimes
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isActive = true
        self.sortOrder = sortOrder
    }

}
