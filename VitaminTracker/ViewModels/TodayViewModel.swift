import Foundation
import SwiftData

@MainActor
@Observable
final class TodayViewModel {
    private var modelContext: ModelContext?

    var supplements: [Supplement] = []
    var todayRecords: [IntakeRecord] = []
    var todayProgress: (completed: Int, total: Int, percentage: Double) = (0, 0, 0)

    var dateDisplay: String {
        let today = Date()
        return "\(today.formattedChineseMD) \(today.weekdayChinese)"
    }

    var isAllCompleted: Bool {
        todayProgress.total > 0 && todayProgress.completed >= todayProgress.total
    }

    func configure(with context: ModelContext) {
        modelContext = context
        refresh()
    }

    func refresh() {
        guard let context = modelContext else { return }
        let todayStart = Date().startOfDay
        let todayEnd = Date().endOfDay

        // Fetch active supplements
        supplements = (try? context.fetch(FetchDescriptor<Supplement>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.sortOrder), SortDescriptor(\.name)]
        ))) ?? []

        // Fetch today's records
        todayRecords = (try? context.fetch(FetchDescriptor<IntakeRecord>(
            predicate: #Predicate { record in
                record.normalizedDate >= todayStart && record.normalizedDate <= todayEnd
            },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        ))) ?? []

        todayProgress = StatisticsCalculator.todayProgress(records: todayRecords, supplements: supplements)
    }

    func recordIntake(for supplement: Supplement) {
        guard let context = modelContext else { return }
        context.insert(IntakeRecord(supplement: supplement, timestamp: Date()))
        try? context.save()
        refresh()
    }

    func undoLastIntake(for supplement: Supplement) {
        guard let context = modelContext else { return }
        if let last = todayRecords.filter({ $0.supplement?.id == supplement.id }).max(by: { $0.timestamp < $1.timestamp }) {
            context.delete(last)
            try? context.save()
            refresh()
        }
    }

    func deleteSupplement(_ supplement: Supplement) {
        guard let context = modelContext else { return }
        NotificationManager.shared.removeReminders(for: supplement)
        context.delete(supplement)
        try? context.save()
        refresh()
    }
}
