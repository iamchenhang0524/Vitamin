import Foundation

extension Date {
    /// 返回当天 00:00:00
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    /// 返回当天 23:59:59
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }

    /// 是否是今天
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    /// 是否是同一天
    func isSameDay(as other: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: other)
    }

    /// 返回从今天往前推 days 天的日期
    static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
    }

    /// 返回从 startOfDay 往前推 days 天
    static func daysAgo(_ days: Int, from date: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: date.startOfDay) ?? date
    }

    /// 格式化：中文月日，如 "7月3日"
    var formattedChineseMD: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter.string(from: self)
    }

    /// 格式化：中文年月日，如 "2026年7月3日"
    var formattedChineseYMD: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: self)
    }

    /// 格式化：星期几
    var weekdayChinese: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "EEEE"
        return formatter.string(from: self)
    }

    /// 月份第一天
    var startOfMonth: Date {
        let components = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: components) ?? self
    }

    /// 月份最后一天
    var endOfMonth: Date {
        var components = DateComponents()
        components.month = 1
        components.day = -1
        return Calendar.current.date(byAdding: components, to: startOfMonth) ?? self
    }

    /// 该月有多少天
    var daysInMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: self)?.count ?? 30
    }

    /// 该月第一天是星期几 (1=周日, 2=周一...)
    var firstWeekdayOfMonth: Int {
        Calendar.current.component(.weekday, from: startOfMonth)
    }

    /// 月份的年份
    var year: Int {
        Calendar.current.component(.year, from: self)
    }

    /// 月份
    var month: Int {
        Calendar.current.component(.month, from: self)
    }

    /// 日期（天）
    var day: Int {
        Calendar.current.component(.day, from: self)
    }

    /// 通过 year/month/day 构建 Date
    static func from(year: Int, month: Int, day: Int) -> Date? {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return Calendar.current.date(from: components)
    }
}
