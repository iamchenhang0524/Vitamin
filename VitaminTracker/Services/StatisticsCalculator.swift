import Foundation

struct StatisticsCalculator {

    // MARK: - Today

    static func todayProgress(records: [IntakeRecord], supplements: [Supplement]) -> (completed: Int, total: Int, percentage: Double) {
        let active = supplements.filter(\.isActive)
        let total = active.reduce(0) { $0 + $1.dailyTargetCount }
        let completed = records.filter { $0.normalizedDate.isToday }.count
        let pct = total > 0 ? min(1.0, Double(completed) / Double(total)) : 0
        return (completed, total, pct)
    }

    // MARK: - Completion Rate

    static func completionRate(days: Int, records: [IntakeRecord], supplements: [Supplement]) -> Double {
        let active = supplements.filter(\.isActive)
        guard !active.isEmpty else { return 0 }
        let today = Date().startOfDay
        let start = Calendar.current.date(byAdding: .day, value: -(days - 1), to: today) ?? today

        let actual = records.filter { $0.normalizedDate >= start && $0.normalizedDate <= today }.count
        var expected = 0
        for sup in active {
            let effStart = max(start, sup.createdAt.startOfDay)
            let effDays = max(1, daysBetween(effStart, today) + 1)
            expected += effDays * sup.dailyTargetCount
        }
        return expected > 0 ? Double(actual) / Double(expected) : 0
    }

    // MARK: - Streak (single pass)

    static func streak(allRecords: [IntakeRecord], supplements: [Supplement]) -> (current: Int, longest: Int) {
        let active = supplements.filter(\.isActive)
        guard !active.isEmpty else { return (0, 0) }

        let today = Date().startOfDay
        let earliest = active.map(\.createdAt.startOfDay).min() ?? today
        let scanStart = max(earliest, Calendar.current.date(byAdding: .day, value: -365, to: today) ?? today)

        var current = 0, longest = 0, running = 0, scanningCurrent = true

        var d = today
        while d >= scanStart {
            let ok = isDayFullyCompleted(date: d, records: allRecords, supplements: active)
            if ok {
                running += 1
                if scanningCurrent { current = running }
                longest = max(longest, running)
            } else if d == today {
                // today not done yet — don't count against streak
            } else {
                if scanningCurrent { scanningCurrent = false }
                running = 0
            }
            guard let prev = Calendar.current.date(byAdding: .day, value: -1, to: d) else { break }
            d = prev
        }
        return (current, longest)
    }

    // MARK: - Per-Supplement

    static func perSupplementRates(supplements: [Supplement], records: [IntakeRecord], days: Int
    ) -> [(supplement: Supplement, rate: Double, completedDays: Int, totalDays: Int)] {
        let active = supplements.filter(\.isActive)
        guard !active.isEmpty else { return [] }
        let today = Date().startOfDay
        let start = Calendar.current.date(byAdding: .day, value: -(days - 1), to: today) ?? today

        return active.map { sup in
            let effStart = max(start, sup.createdAt.startOfDay)
            let effDays = max(1, daysBetween(effStart, today) + 1)
            let expected = effDays * sup.dailyTargetCount
            let actual = records.filter {
                $0.supplement?.id == sup.id && $0.normalizedDate >= effStart && $0.normalizedDate <= today
            }.count
            let rate = expected > 0 ? Double(actual) / Double(expected) : 0
            return (sup, rate, actual, expected)
        }
    }

    // MARK: - Fully Completed / Missed

    static func fullyCompletedDays(days: Int, records: [IntakeRecord], supplements: [Supplement]) -> Int {
        countDays(days: days, records: records, supplements: supplements) { date, recs, sups in
            isDayFullyCompleted(date: date, records: recs, supplements: sups)
        }
    }

    static func missedDaysCount(days: Int, records: [IntakeRecord], supplements: [Supplement]) -> Int {
        countDays(days: days, records: records, supplements: supplements) { date, recs, sups in
            !isDayFullyCompleted(date: date, records: recs, supplements: sups) && hasAnyPlan(date: date, supplements: sups)
        }
    }

    private static func countDays(days: Int, records: [IntakeRecord], supplements: [Supplement], predicate: (Date, [IntakeRecord], [Supplement]) -> Bool) -> Int {
        let active = supplements.filter(\.isActive)
        guard !active.isEmpty else { return 0 }
        let today = Date().startOfDay
        let start = Calendar.current.date(byAdding: .day, value: -(days - 1), to: today) ?? today
        var count = 0, d = start
        while d <= today {
            if predicate(d, records, active) { count += 1 }
            guard let next = Calendar.current.date(byAdding: .day, value: 1, to: d) else { break }
            d = next
        }
        return count
    }

    // MARK: - Calendar

    static func overallStatus(date: Date, records: [IntakeRecord], supplements: [Supplement]) -> DailyOverallStatus {
        let active = supplements.filter { $0.isActive && $0.createdAt.startOfDay <= date }
        guard !active.isEmpty else { return .noPlan }
        if isDayFullyCompleted(date: date, records: records, supplements: active) { return .completed }
        return records.contains(where: { $0.normalizedDate == date }) ? .partial : .missed
    }

    // MARK: - Helpers

    static func isDayFullyCompleted(date: Date, records: [IntakeRecord], supplements: [Supplement]) -> Bool {
        for sup in supplements where sup.isActive {
            guard sup.createdAt.startOfDay <= date else { continue }
            let cnt = records.filter { $0.supplement?.id == sup.id && $0.normalizedDate == date }.count
            if cnt < sup.dailyTargetCount { return false }
        }
        return true
    }

    static func hasAnyPlan(date: Date, supplements: [Supplement]) -> Bool {
        supplements.contains { $0.isActive && $0.createdAt.startOfDay <= date }
    }

    private static func daysBetween(_ start: Date, _ end: Date) -> Int {
        Calendar.current.dateComponents([.day], from: start.startOfDay, to: end.startOfDay).day ?? 0
    }
}
