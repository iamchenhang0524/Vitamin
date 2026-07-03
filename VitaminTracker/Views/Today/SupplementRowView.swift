import SwiftUI

// MARK: - Supplement Row View

/// 今日补剂列表中的每一行
struct SupplementRowView: View {
    let supplement: Supplement
    let todayRecords: [IntakeRecord]
    let onTake: () -> Void
    let onUndo: () -> Void

    private var intakeCount: Int {
        todayRecords.filter { $0.supplement?.id == supplement.id }.count
    }

    private var target: Int { supplement.dailyTargetCount }

    private var progress: Double {
        guard target > 0 else { return 0 }
        return min(1.0, Double(intakeCount) / Double(target))
    }

    private var status: SupplementDayStatus {
        if intakeCount == 0 { return .notStarted }
        if intakeCount < target { return .inProgress }
        return .completed
    }

    private var isDone: Bool { intakeCount >= target }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                // 分类图标
                Image(systemName: supplement.category.systemImage)
                    .font(.body)
                    .foregroundColor(supplement.category.color)
                    .frame(width: 42, height: 42)
                    .background(supplement.category.color.opacity(0.12))
                    .clipShape(Circle())

                // 信息
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(supplement.name)
                            .font(.body)
                            .fontWeight(.medium)
                        Image(systemName: status.systemImage)
                            .font(.caption)
                            .foregroundColor(status.color)
                    }
                    HStack(spacing: 8) {
                        if !supplement.dosage.isEmpty {
                            Text(supplement.dosage).font(.caption).foregroundColor(.secondary)
                        }
                        Text("·").foregroundColor(.secondary)
                        Text(supplement.suggestedTime.rawValue).font(.caption).foregroundColor(.secondary)
                    }
                    Text("\(intakeCount) / \(target) 次")
                        .font(.caption2)
                        .foregroundColor(status.color)
                }

                Spacer()

                // 操作按钮
                HStack(spacing: 8) {
                    if intakeCount > 0 {
                        Button(action: onUndo) {
                            Image(systemName: "arrow.uturn.backward")
                                .font(.caption).foregroundColor(.secondary)
                                .frame(width: 28, height: 28)
                                .background(Color(.systemGray6)).clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        onTake()
                    } label: {
                        Image(systemName: isDone ? "checkmark" : "plus")
                            .font(.subheadline).fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(isDone ? Color.green : Color.green.opacity(0.8))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(isDone)
                    .opacity(isDone ? 0.5 : 1)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            LinearProgressBar(progress: progress, color: status.color)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(status == .completed ? Color.green.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}
