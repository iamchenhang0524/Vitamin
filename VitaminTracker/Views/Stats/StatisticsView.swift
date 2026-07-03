import SwiftUI
import SwiftData

// MARK: - Statistics View

/// 统计页 — 展示服用习惯和完成率
struct StatisticsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = StatisticsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                if viewModel.supplements.isEmpty {
                    emptyState
                } else {
                    VStack(spacing: 16) {
                        // 概览卡片
                        overviewSection

                        // 连续天数
                        streakSection

                        // 月度统计
                        monthlySummarySection

                        // 各补剂完成率排行
                        perSupplementSection
                    }
                    .padding()
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("统计")
            .onAppear {
                viewModel.configure(with: modelContext)
            }
            .refreshable {
                viewModel.refresh()
            }
        }
    }

    // MARK: - Overview Cards

    private var overviewSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "完成率概览", icon: "chart.bar.fill")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                StatCard(
                    title: "今日完成率",
                    value: String(format: "%.0f%%", viewModel.todayRate * 100),
                    subtitle: nil,
                    systemImage: "sun.max.fill",
                    color: .orange
                )

                StatCard(
                    title: "7天完成率",
                    value: String(format: "%.0f%%", viewModel.weekRate * 100),
                    subtitle: nil,
                    systemImage: "calendar.badge.clock",
                    color: .blue
                )

                StatCard(
                    title: "30天完成率",
                    value: String(format: "%.0f%%", viewModel.monthRate * 100),
                    subtitle: "\(viewModel.fullyCompletedDaysInMonth)/30 天全部完成",
                    systemImage: "calendar.badge.checkmark",
                    color: .green
                )

                StatCard(
                    title: "漏服天数",
                    value: "\(viewModel.missedDaysInMonth)",
                    subtitle: "近30天",
                    systemImage: "exclamationmark.triangle.fill",
                    color: viewModel.missedDaysInMonth > 5 ? .red : .orange
                )
            }
        }
    }

    // MARK: - Streak Section

    private var streakSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "连续记录", icon: "flame.fill")

            HStack(spacing: 12) {
                // 当前连续
                streakCard(
                    title: "当前连续",
                    value: "\(viewModel.currentStreak)",
                    unit: "天",
                    systemImage: "flame.fill",
                    color: .orange
                )

                // 最长连续
                streakCard(
                    title: "最长连续",
                    value: "\(viewModel.longestStreak)",
                    unit: "天",
                    systemImage: "trophy.fill",
                    color: .yellow
                )
            }
        }
    }

    private func streakCard(title: String, value: String, unit: String, systemImage: String, color: Color) -> some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.12))
                .clipShape(Circle())

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    // MARK: - Monthly Summary

    private var monthlySummarySection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "本月概览", icon: "chart.pie.fill")

            VStack(spacing: 8) {
                summaryRow(
                    label: "全部完成",
                    value: "\(viewModel.fullyCompletedDaysInMonth) 天",
                    color: .green,
                    icon: "checkmark.circle.fill"
                )
                summaryRow(
                    label: "有漏服",
                    value: "\(viewModel.missedDaysInMonth) 天",
                    color: .orange,
                    icon: "exclamationmark.circle.fill"
                )
                summaryRow(
                    label: "无计划",
                    value: "\(30 - viewModel.fullyCompletedDaysInMonth - viewModel.missedDaysInMonth) 天",
                    color: .secondary,
                    icon: "minus.circle.fill"
                )
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
        }
    }

    private func summaryRow(label: String, value: String, color: Color, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }

    // MARK: - Per Supplement Rates

    private var perSupplementSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "各补剂完成率（近30天）", icon: "list.number")

            VStack(spacing: 0) {
                ForEach(Array(viewModel.perSupplementRates.enumerated()), id: \.offset) { index, item in
                    SupplementRateRow(
                        name: item.supplement.name,
                        dosage: item.supplement.dosage,
                        category: item.supplement.category,
                        rate: item.rate,
                        completedDays: item.completedDays,
                        totalDays: item.totalDays
                    )
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                    if index < viewModel.perSupplementRates.count - 1 {
                        Divider()
                            .padding(.horizontal, 16)
                    }
                }
            }
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 56))
                .foregroundColor(.green.opacity(0.3))
                .padding(.top, 80)

            Text("暂无统计数据")
                .font(.title3)
                .fontWeight(.medium)

            Text("添加补剂并开始记录后\n这里会展示你的服用统计")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    StatisticsView()
        .modelContainer(for: [Supplement.self, IntakeRecord.self, ReminderTime.self])
}
