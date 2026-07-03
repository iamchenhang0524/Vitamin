import SwiftUI
import SwiftData

// MARK: - Calendar View

/// 日历页 — 月视图日历 + 日期详情
struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = CalendarViewModel()
    @State private var selectedDate: Date?
    @State private var showingDayDetail = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 图例
                    legendSection

                    // 月份切换
                    monthNavigation

                    // 日历网格
                    CalendarGridView(
                        currentMonth: viewModel.currentMonth,
                        dailyStatusCache: viewModel.dailyStatusCache,
                        onDayTapped: { date in
                            let status = viewModel.status(for: date)
                            guard status != .noPlan else { return }
                            selectedDate = date
                            showingDayDetail = true
                        }
                    )
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("日历")
            .onAppear {
                viewModel.configure(with: modelContext)
            }
            .sheet(isPresented: $showingDayDetail) {
                if let date = selectedDate {
                    DayDetailView(
                        date: date,
                        details: viewModel.detail(for: date)
                    )
                }
            }
        }
    }

    // MARK: - Legend

    private var legendSection: some View {
        HStack(spacing: 20) {
            legendItem(color: .green, label: "全部完成")
            legendItem(color: .orange, label: "部分完成")
            legendItem(color: .red.opacity(0.5), label: "未完成")
            legendItem(color: .clear, label: "无计划")
        }
        .font(.caption)
        .padding(.horizontal)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .overlay(
                    Circle().stroke(Color.secondary.opacity(0.3), lineWidth: color == .clear ? 0.5 : 0)
                )
            Text(label)
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Month Navigation

    private var monthNavigation: some View {
        HStack {
            Button {
                viewModel.goToPreviousMonth()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.body)
                    .foregroundColor(.primary)
                    .frame(width: 36, height: 36)
                    .background(Color(.systemGray6))
                    .clipShape(Circle())
            }

            Spacer()

            VStack(spacing: 2) {
                Text(viewModel.monthTitle)
                    .font(.title3)
                    .fontWeight(.semibold)

                // 当月统计摘要
                if let monthStart = Date.from(
                    year: viewModel.currentMonth.year,
                    month: viewModel.currentMonth.month,
                    day: 1
                ) {
                    let completedDays = viewModel.dailyStatusCache
                        .filter { $0.key >= monthStart && $0.key <= viewModel.currentMonth.endOfMonth && $0.value == .completed }
                        .count
                    Text("\(completedDays) 天全部完成")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Button {
                viewModel.goToNextMonth()
            } label: {
                Image(systemName: "chevron.right")
                    .font(.body)
                    .foregroundColor(.primary)
                    .frame(width: 36, height: 36)
                    .background(Color(.systemGray6))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: [Supplement.self, IntakeRecord.self, ReminderTime.self])
}
