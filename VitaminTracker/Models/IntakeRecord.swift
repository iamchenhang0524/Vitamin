import Foundation
import SwiftData

// MARK: - IntakeRecord Model

/// 单次服用记录。每次用户点击「服用」便创建一条。
/// 每天某补剂服用次数 = 该天内该补剂 IntakeRecord 数量。
@Model
final class IntakeRecord {
    var id: UUID
    var supplement: Supplement?
    var timestamp: Date

    /// 日期标准化：以当天 00:00:00 存储，方便 SwiftData 谓词查询
    var normalizedDate: Date

    init(supplement: Supplement, timestamp: Date = Date()) {
        self.id = UUID()
        self.supplement = supplement
        self.timestamp = timestamp
        self.normalizedDate = Calendar.current.startOfDay(for: timestamp)
    }
}
