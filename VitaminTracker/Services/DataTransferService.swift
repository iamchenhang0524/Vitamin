import Foundation
import SwiftData

// MARK: - Data Transfer DTOs (Codable for JSON export/import)

struct ExportData: Codable {
    var version: Int = 1
    var exportedAt: Date = Date()
    var supplements: [SupplementDTO]
    var records: [IntakeRecordDTO]
}

struct SupplementDTO: Codable {
    var name: String
    var categoryRaw: String
    var dosage: String
    var dailyTargetCount: Int
    var suggestedTimeRaw: String
    var notes: String
    var reminderEnabled: Bool
    var reminderTimes: [ReminderTimeDTO]
    var createdAt: Date
    var isActive: Bool
    var sortOrder: Int
}

struct ReminderTimeDTO: Codable {
    var hour: Int
    var minute: Int
}

struct IntakeRecordDTO: Codable {
    var supplementName: String
    var timestamp: Date
}

// MARK: - Data Transfer Service

/// 负责导入导出 JSON 数据
struct DataTransferService {

    // MARK: - Export

    /// 将所有数据导出为 JSON Data
    static func exportJSON(modelContext: ModelContext) throws -> Data {
        let supplements = try modelContext.fetch(FetchDescriptor<Supplement>())
        let records = try modelContext.fetch(FetchDescriptor<IntakeRecord>())

        let supplementDTOs = supplements.map { sup -> SupplementDTO in
            let times = (sup.reminderTimes ?? []).map { ReminderTimeDTO(hour: $0.hour, minute: $0.minute) }
            return SupplementDTO(
                name: sup.name,
                categoryRaw: sup.categoryRaw,
                dosage: sup.dosage,
                dailyTargetCount: sup.dailyTargetCount,
                suggestedTimeRaw: sup.suggestedTimeRaw,
                notes: sup.notes,
                reminderEnabled: sup.reminderEnabled,
                reminderTimes: times,
                createdAt: sup.createdAt,
                isActive: sup.isActive,
                sortOrder: sup.sortOrder
            )
        }

        let recordDTOs = records.map { rec -> IntakeRecordDTO in
            IntakeRecordDTO(
                supplementName: rec.supplement?.name ?? "(已删除)",
                timestamp: rec.timestamp
            )
        }

        let export = ExportData(supplements: supplementDTOs, records: recordDTOs)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(export)
    }

    /// 生成导出文件名
    static func exportFileName() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        return "VitaminTracker_\(formatter.string(from: Date())).json"
    }

    // MARK: - Import

    /// 从 JSON Data 导入数据（增量导入，不覆盖现有数据）
    /// 返回导入统计
    static func importJSON(from data: Data, modelContext: ModelContext) throws -> (supplements: Int, records: Int) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let export = try decoder.decode(ExportData.self, from: data)

        // 建立 名称 → 已有 Supplement 的映射，用于匹配记录
        let existingSupplements = try modelContext.fetch(FetchDescriptor<Supplement>())
        var nameToSupplement: [String: Supplement] = [:]
        for sup in existingSupplements {
            nameToSupplement[sup.name] = sup
        }

        var importedSupplements = 0
        var importedRecords = 0

        // 导入补剂（按名称去重，已存在则跳过）
        for dto in export.supplements {
            if nameToSupplement[dto.name] != nil { continue } // 已存在，跳过

            let reminderTimes = dto.reminderTimes.map { ReminderTime(hour: $0.hour, minute: $0.minute) }
            let supplement = Supplement(
                name: dto.name,
                category: SupplementCategory(rawValue: dto.categoryRaw) ?? .other,
                dosage: dto.dosage,
                dailyTargetCount: dto.dailyTargetCount,
                suggestedTime: SuggestedTime(rawValue: dto.suggestedTimeRaw) ?? .any,
                notes: dto.notes,
                reminderEnabled: dto.reminderEnabled,
                reminderTimes: reminderTimes,
                sortOrder: dto.sortOrder
            )
            supplement.createdAt = dto.createdAt
            supplement.isActive = dto.isActive
            modelContext.insert(supplement)
            nameToSupplement[dto.name] = supplement
            importedSupplements += 1
        }

        // 导入记录
        for dto in export.records {
            guard let supplement = nameToSupplement[dto.supplementName] else {
                // 该补剂不存在于已有或新导入的列表中，跳过该记录
                continue
            }
            let record = IntakeRecord(supplement: supplement, timestamp: dto.timestamp)
            modelContext.insert(record)
            importedRecords += 1
        }

        try modelContext.save()
        return (importedSupplements, importedRecords)
    }
}
