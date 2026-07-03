import SwiftUI

// MARK: - Content View

/// 主容器 — TabView 底部导航
struct ContentView: View {
    @State private var selectedTab: Tab = .today

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem {
                    Label("今日", systemImage: selectedTab == .today ? "sun.max.fill" : "sun.max")
                }
                .tag(Tab.today)

            CalendarView()
                .tabItem {
                    Label("日历", systemImage: selectedTab == .calendar ? "calendar.circle.fill" : "calendar")
                }
                .tag(Tab.calendar)

            StatisticsView()
                .tabItem {
                    Label("统计", systemImage: selectedTab == .stats ? "chart.bar.fill" : "chart.bar")
                }
                .tag(Tab.stats)

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: selectedTab == .settings ? "gearshape.fill" : "gearshape")
                }
                .tag(Tab.settings)
        }
        .tint(.green)
    }
}

// MARK: - Tab Enum

enum Tab: Hashable {
    case today
    case calendar
    case stats
    case settings
}

#Preview {
    ContentView()
        .modelContainer(for: [Supplement.self, IntakeRecord.self, ReminderTime.self])
}
