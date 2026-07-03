import SwiftUI

// MARK: - Stat Card

/// 统计卡片，用于统计页
struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let systemImage: String
    let color: Color

    init(
        title: String,
        value: String,
        subtitle: String? = nil,
        systemImage: String,
        color: Color = .green
    ) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.color = color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 图标
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            // 数值
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.primary)

            // 标题
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            // 副标题
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Supplement Rate Row

/// 单个补剂的完成率行（用于排行榜）
struct SupplementRateRow: View {
    let name: String
    let dosage: String
    let category: SupplementCategory
    let rate: Double
    let completedDays: Int
    let totalDays: Int

    var body: some View {
        HStack(spacing: 12) {
            // 分类图标
            Image(systemName: category.systemImage)
                .font(.body)
                .foregroundColor(category.color)
                .frame(width: 36, height: 36)
                .background(category.color.opacity(0.12))
                .clipShape(Circle())

            // 名称和剂量
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.body)
                    .fontWeight(.medium)
                if !dosage.isEmpty {
                    Text(dosage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // 进度条
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.0f%%", rate * 100))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(rate >= 0.8 ? .green : (rate >= 0.5 ? .orange : .red))
                Text("\(completedDays)/\(totalDays)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

}

#Preview {
    VStack(spacing: 16) {
        StatCard(
            title: "本周完成率",
            value: "85%",
            subtitle: "17/20 天完成",
            systemImage: "calendar.badge.checkmark"
        )
        SupplementRateRow(
            name: "维生素 C",
            dosage: "1000mg",
            category: .vitamin,
            rate: 0.85,
            completedDays: 17,
            totalDays: 20
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
