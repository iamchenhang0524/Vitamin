import Foundation
import SwiftData
import SwiftUI

// MARK: - Supplement ViewModel

/// 管理补剂的增删改查，以及提醒同步
@MainActor
@Observable
final class SupplementViewModel {
    private var modelContext: ModelContext?

    var supplements: [Supplement] = []

    func configure(with context: ModelContext) {
        self.modelContext = context
        fetchSupplements()
    }

    // MARK: - Fetch

    func fetchSupplements() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<Supplement>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.sortOrder), SortDescriptor(\.name)]
        )
        do {
            supplements = try context.fetch(descriptor)
        } catch {
            print("❌ 获取补剂列表失败: \(error.localizedDescription)")
        }
    }

    // MARK: - CRUD

    func addSupplement(_ supplement: Supplement) {
        guard let context = modelContext else { return }
        context.insert(supplement)
        save()
        NotificationManager.shared.rescheduleReminders(for: supplement)
    }

    func updateSupplement(_ supplement: Supplement) {
        supplement.updatedAt = Date()
        save()
        NotificationManager.shared.rescheduleReminders(for: supplement)
    }

    func deleteSupplement(_ supplement: Supplement) {
        guard let context = modelContext else { return }
        NotificationManager.shared.removeReminders(for: supplement)
        context.delete(supplement)
        save()
    }

    func toggleActive(_ supplement: Supplement) {
        supplement.isActive.toggle()
        supplement.updatedAt = Date()
        save()
        if supplement.isActive {
            NotificationManager.shared.rescheduleReminders(for: supplement)
        } else {
            NotificationManager.shared.removeReminders(for: supplement)
        }
    }

    // MARK: - Save

    private func save() {
        guard let context = modelContext else { return }
        do {
            try context.save()
            fetchSupplements()
        } catch {
            print("❌ 保存失败: \(error.localizedDescription)")
        }
    }

    // MARK: - Sample Data (for preview / first launch)

    static func insertSampleData(into context: ModelContext) {
        // 检查是否已有数据
        let descriptor = FetchDescriptor<Supplement>()
        if let count = try? context.fetchCount(descriptor), count > 0 {
            return // 已有数据，不重复添加
        }

        let samples: [(String, SupplementCategory, String, Int, SuggestedTime)] = [
            ("维生素 C", .vitamin, "1000mg", 1, .afterBreakfast),
            ("维生素 D₃", .vitamin, "2000 IU", 1, .afterBreakfast),
            ("鱼油", .other, "1000mg", 2, .afterLunch),
            ("镁", .mineral, "400mg", 1, .beforeBed),
            ("锌", .mineral, "30mg", 1, .afterDinner),
            ("复合维生素 B", .vitamin, "1 粒", 1, .afterBreakfast),
        ]

        for (index, (name, category, dosage, target, time)) in samples.enumerated() {
            let supplement = Supplement(
                name: name,
                category: category,
                dosage: dosage,
                dailyTargetCount: target,
                suggestedTime: time,
                notes: "",
                reminderEnabled: false,
                reminderTimes: [],
                sortOrder: index
            )
            context.insert(supplement)
        }
        try? context.save()
    }
}
