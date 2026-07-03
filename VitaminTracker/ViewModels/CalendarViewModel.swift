import Foundation
import SwiftData

@MainActor
@Observable
final class CalendarViewModel {
    private var modelContext: ModelContext?
    var supplements: [Supplement] = []
    var allRecords: [IntakeRecord] = []
    var currentMonth = Date()
    var dailyStatusCache: [Date: DailyOverallStatus] = [:]

    var monthTitle: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年M月"
        return f.string(from: currentMonth)
    }

    func configure(with context: ModelContext) { modelContext = context; refresh() }

    func refresh() {
        guard let context = modelContext else { return }
        supplements = (try? context.fetch(FetchDescriptor<Supplement>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.sortOrder)]
        ))) ?? []

        let rangeStart = Calendar.current.date(byAdding: .day, value: -7, to: currentMonth.startOfMonth)!
        let rangeEnd = Calendar.current.date(byAdding: .day, value: 7, to: currentMonth.endOfMonth)!
        allRecords = (try? context.fetch(FetchDescriptor<IntakeRecord>(
            predicate: #Predicate { $0.normalizedDate >= rangeStart && $0.normalizedDate <= rangeEnd }
        ))) ?? []

        dailyStatusCache.removeAll()
        var d = rangeStart
        while d <= rangeEnd {
            dailyStatusCache[d] = StatisticsCalculator.overallStatus(date: d, records: allRecords, supplements: supplements)
            d = Calendar.current.date(byAdding: .day, value: 1, to: d) ?? d
        }
    }

    func status(for date: Date) -> DailyOverallStatus { dailyStatusCache[date.startOfDay] ?? .noPlan }

    func detail(for date: Date) -> [(Supplement, SupplementDayStatus, Int)] {
        let ds = date.startOfDay
        return supplements.map { sup in
            let cnt = allRecords.filter { $0.supplement?.id == sup.id && $0.normalizedDate == ds }.count
            let st: SupplementDayStatus = cnt == 0 ? .notStarted : cnt < sup.dailyTargetCount ? .inProgress : .completed
            return (sup, st, cnt)
        }
    }

    func goToPreviousMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
        refresh()
    }

    func goToNextMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
        refresh()
    }
}
