import SwiftUI

// MARK: - Calendar Day Cell

/// 日历中的单个日期格子
struct CalendarDayCell: View {
    let date: Date
    let status: DailyOverallStatus
    let isToday: Bool
    let isCurrentMonth: Bool

    var body: some View {
        VStack(spacing: 2) {
            // 日期数字和状态图标
            ZStack {
                // 今天高亮背景
                if isToday {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 32, height: 32)
                }

                // 状态指示环
                Circle()
                    .stroke(statusColor, lineWidth: isToday ? 0 : 1.5)
                    .frame(width: 32, height: 32)

                // 日期数字
                Text("\(date.day)")
                    .font(.system(size: 14, weight: isToday ? .bold : .regular))
                    .foregroundColor(textColor)
            }

            // 状态小圆点
            Circle()
                .fill(statusColor)
                .frame(width: 4, height: 4)
                .opacity(status == .noPlan ? 0 : 1)
        }
        .frame(height: 44)
        .opacity(isCurrentMonth ? 1 : 0.3)
    }

    private var textColor: Color {
        if isToday { return .white }
        return isCurrentMonth ? .primary : .secondary
    }

    private var statusColor: Color {
        switch status {
        case .completed: .green
        case .partial: .orange
        case .missed: .red.opacity(0.5)
        case .noPlan: .clear
        }
    }
}

// MARK: - Calendar Grid View

/// 月历网格
struct CalendarGridView: View {
    let currentMonth: Date
    let dailyStatusCache: [Date: DailyOverallStatus]
    let onDayTapped: (Date) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
    private let weekdayLabels = ["日", "一", "二", "三", "四", "五", "六"]

    var body: some View {
        VStack(spacing: 6) {
            // 星期标签
            HStack(spacing: 0) {
                ForEach(weekdayLabels, id: \.self) { label in
                    Text(label)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            // 日期网格
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(calendarDays, id: \.self) { date in
                    if let date = date {
                        CalendarDayCell(
                            date: date,
                            status: dailyStatusCache[date.startOfDay] ?? .noPlan,
                            isToday: date.isToday,
                            isCurrentMonth: Calendar.current.isDate(date, equalTo: currentMonth, toGranularity: .month)
                        )
                        .onTapGesture { onDayTapped(date) }
                    } else {
                        // 空白占位
                        Color.clear
                            .frame(height: 44)
                    }
                }
            }
        }
    }

    /// 生成该月日历所需的所有日期和占位 nil
    private var calendarDays: [Date?] {
        var days: [Date?] = []

        let monthStart = currentMonth.startOfMonth
        let daysInMonth = currentMonth.daysInMonth
        let firstWeekday = currentMonth.firstWeekdayOfMonth // 1=周日

        // 月前空白占位（填充到该月第一天对应的星期）
        let leadingBlanks = firstWeekday - 1
        for _ in 0..<leadingBlanks {
            days.append(nil)
        }

        // 月份中的每一天
        for day in 1...daysInMonth {
            if let date = Date.from(year: currentMonth.year, month: currentMonth.month, day: day) {
                days.append(date)
            }
        }

        // 补足到 7 的倍数
        while days.count % 7 != 0 {
            days.append(nil)
        }

        return days
    }
}

#Preview {
    CalendarGridView(
        currentMonth: Date(),
        dailyStatusCache: [:],
        onDayTapped: { _ in }
    )
    .padding()
}
