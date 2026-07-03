import Foundation
import SwiftData

// MARK: - Statistics ViewModel

/// 管理统计数据
@MainActor
@Observable
final class StatisticsViewModel {
    private var modelContext: ModelContext?

    var supplements: [Supplement] = []
    var recentRecords: [IntakeRecord] = []     // 近30天（速率统计用）
    var allRecords: [IntakeRecord] = []         // 全部（连续天数用）

    // 统计结果
    var todayRate: Double = 0
    var weekRate: Double = 0
    var monthRate: Double = 0
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var fullyCompletedDaysInMonth: Int = 0
    var missedDaysInMonth: Int = 0
    var perSupplementRates: [(supplement: Supplement, rate: Double, completedDays: Int, totalDays: Int)] = []

    func configure(with context: ModelContext) {
        self.modelContext = context
        refresh()
    }

    // MARK: - Refresh

    func refresh() {
        fetchData()
        calculate()
    }

    private func fetchData() {
        guard let context = modelContext else { return }

        // 活跃补剂
        let supDescriptor = FetchDescriptor<Supplement>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        supplements = (try? context.fetch(supDescriptor)) ?? []

        // 近30天记录 — 用于完成率统计
        let thirtyDaysAgo = Date.daysAgo(30)
        let recentDescriptor = FetchDescriptor<IntakeRecord>(
            predicate: #Predicate { record in
                record.normalizedDate >= thirtyDaysAgo
            },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        recentRecords = (try? context.fetch(recentDescriptor)) ?? []

        // 全部记录 — 用于连续天数统计
        let allDescriptor = FetchDescriptor<IntakeRecord>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        allRecords = (try? context.fetch(allDescriptor)) ?? []
    }

    private func calculate() {
        todayRate = StatisticsCalculator.completionRate(days: 1, records: recentRecords, supplements: supplements)
        weekRate = StatisticsCalculator.completionRate(days: 7, records: recentRecords, supplements: supplements)
        monthRate = StatisticsCalculator.completionRate(days: 30, records: recentRecords, supplements: supplements)

        let streaks = StatisticsCalculator.streak(allRecords: allRecords, supplements: supplements)
        currentStreak = streaks.current
        longestStreak = streaks.longest

        fullyCompletedDaysInMonth = StatisticsCalculator.fullyCompletedDays(
            days: 30, records: recentRecords, supplements: supplements
        )
        missedDaysInMonth = StatisticsCalculator.missedDaysCount(
            days: 30, records: recentRecords, supplements: supplements
        )

        perSupplementRates = StatisticsCalculator.perSupplementRates(
            supplements: supplements,
            records: recentRecords,
            days: 30
        ).sorted { $0.rate > $1.rate }
    }
}
