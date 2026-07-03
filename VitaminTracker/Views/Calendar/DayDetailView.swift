import SwiftUI

// MARK: - Day Detail View

struct DayDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let date: Date
    let details: [(supplement: Supplement, status: SupplementDayStatus, count: Int)]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(details.indices, id: \.self) { index in
                        let d = details[index]
                        HStack(spacing: 12) {
                            Image(systemName: d.supplement.category.systemImage)
                                .font(.body)
                                .foregroundColor(d.supplement.category.color)
                                .frame(width: 36, height: 36)
                                .background(d.supplement.category.color.opacity(0.12))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(d.supplement.name).font(.body).fontWeight(.medium)
                                Text("\(d.supplement.dosage) · \(d.supplement.suggestedTime.rawValue)")
                                    .font(.caption).foregroundColor(.secondary)
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(d.count) / \(d.supplement.dailyTargetCount)")
                                    .font(.subheadline).fontWeight(.semibold)
                                    .foregroundColor(d.status.color)
                                Text(d.status == .notStarted ? "未服用" : d.status == .inProgress ? "部分完成" : "已完成")
                                    .font(.caption2).foregroundColor(d.status.color)
                            }
                        }
                    }
                } header: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(date.formattedChineseYMD).font(.headline)
                        Text(date.weekdayChinese).font(.subheadline).foregroundColor(.secondary)
                    }
                    .textCase(nil).padding(.vertical, 4)
                } footer: {
                    if !details.allSatisfy({ $0.status == .completed || $0.status == .exceeded }) {
                        Text("当天有未完成的补剂服用计划").foregroundColor(.orange)
                    }
                }
            }
            .navigationTitle("服用详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }.fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    DayDetailView(
        date: Date(),
        details: [(Supplement(name: "维生素 C", category: .vitamin, dosage: "1000mg", dailyTargetCount: 2), .inProgress, 1)]
    )
}
