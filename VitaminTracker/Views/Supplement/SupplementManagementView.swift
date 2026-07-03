import SwiftUI
import SwiftData

// MARK: - Supplement Management View

/// 管理所有补剂（查看、编辑、删除）
struct SupplementManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var supplements: [Supplement]

    @State private var supplementToEdit: Supplement?
    @State private var supplementToDelete: Supplement?
    @State private var showingDeleteAlert = false

    init() {
        _supplements = Query(
            filter: #Predicate { $0.isActive == true },
            sort: [SortDescriptor(\.sortOrder), SortDescriptor(\.name)]
        )
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("管理补剂")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("关闭") { dismiss() }
                    }
                }
                .alert("确认删除", isPresented: $showingDeleteAlert) {
                    Button("取消", role: .cancel) { supplementToDelete = nil }
                    Button("删除", role: .destructive) {
                        if let sup = supplementToDelete {
                            deleteSupplement(sup)
                        }
                        supplementToDelete = nil
                    }
                } message: {
                    if let name = supplementToDelete?.name {
                        Text("确定要删除「\(name)」吗？相关的服用记录也会一并删除，此操作不可恢复。")
                    }
                }
                .sheet(item: $supplementToEdit) { supplement in
                    AddEditSupplementView(editingSupplement: supplement)
                }
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        if supplements.isEmpty {
            ContentUnavailableView(
                "没有补剂",
                systemImage: "pills",
                description: Text("点击左上角关闭返回")
            )
        } else {
            List {
                ForEach(supplements) { supplement in
                    supplementRow(supplement)
                }
            }
        }
    }

    // MARK: - Row

    private func supplementRow(_ supplement: Supplement) -> some View {
        Button {
            supplementToEdit = supplement
        } label: {
            HStack(spacing: 12) {
                Image(systemName: supplement.category.systemImage)
                    .font(.body)
                    .foregroundColor(supplement.category.color)
                    .frame(width: 36, height: 36)
                    .background(supplement.category.color.opacity(0.12))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(supplement.name)
                        .font(.body)
                        .foregroundColor(.primary)
                    Text("\(supplement.dosage) · 每天 \(supplement.dailyTargetCount) 次")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                supplementToDelete = supplement
                showingDeleteAlert = true
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
    }

    // MARK: - Helpers

    private func deleteSupplement(_ supplement: Supplement) {
        NotificationManager.shared.removeReminders(for: supplement)
        modelContext.delete(supplement)
        try? modelContext.save()
    }

}
