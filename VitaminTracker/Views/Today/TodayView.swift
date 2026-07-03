import SwiftUI
import SwiftData

// MARK: - Today View

/// 首页 — 今日服用概览与打卡
struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = TodayViewModel()
    @State private var showingAddSheet = false
    @State private var supplementToDelete: Supplement?
    @State private var showingDeleteAlert = false
    @State private var supplementToEdit: Supplement?

    var body: some View {
        NavigationStack {
            List {
                // MARK: 头部 - 日期 & 进度环
                Section {
                    headerSection
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                }

                // MARK: 补剂列表
                if viewModel.supplements.isEmpty {
                    Section {
                        emptyState
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                    }
                } else {
                    Section {
                        ForEach(viewModel.supplements) { supplement in
                            SupplementRowView(
                                supplement: supplement,
                                todayRecords: viewModel.todayRecords,
                                onTake: { viewModel.recordIntake(for: supplement) },
                                onUndo: { viewModel.undoLastIntake(for: supplement) }
                            )
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button {
                                    supplementToEdit = supplement
                                } label: {
                                    Label("编辑", systemImage: "pencil")
                                }
                                .tint(.blue)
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
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("今日")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditSupplementView()
                    .onDisappear { viewModel.refresh() }
            }
            .sheet(item: $supplementToEdit) { supplement in
                AddEditSupplementView(editingSupplement: supplement)
                    .onDisappear { viewModel.refresh() }
            }
            .alert("确认删除", isPresented: $showingDeleteAlert) {
                Button("取消", role: .cancel) {
                    supplementToDelete = nil
                }
                Button("删除", role: .destructive) {
                    if let supplement = supplementToDelete {
                        viewModel.deleteSupplement(supplement)
                    }
                    supplementToDelete = nil
                }
            } message: {
                if let name = supplementToDelete?.name {
                    Text("确定要删除「\(name)」吗？相关的服用记录也会一并删除，此操作不可恢复。")
                }
            }
            .onAppear {
                viewModel.configure(with: modelContext)
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 16) {
            Text(viewModel.dateDisplay)
                .font(.subheadline)
                .foregroundColor(.secondary)

            ProgressRing(
                progress: viewModel.todayProgress.percentage,
                completed: viewModel.todayProgress.completed,
                total: viewModel.todayProgress.total
            )

            if viewModel.todayProgress.total == 0 {
                Text("还没有添加补剂")
                    .font(.headline)
                    .foregroundColor(.secondary)
            } else if viewModel.isAllCompleted {
                Label("今日全部完成 🎉", systemImage: "sparkles")
                    .font(.headline)
                    .foregroundColor(.green)
            } else {
                Text("还差 \(viewModel.todayProgress.total - viewModel.todayProgress.completed) 次")
                    .font(.headline)
                    .foregroundColor(.orange)
            }

            if viewModel.isAllCompleted && viewModel.todayProgress.total > 0 {
                Text("太棒了！今天的补剂都吃完啦")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "pills.fill")
                .font(.system(size: 60))
                .foregroundColor(.green.opacity(0.3))
                .padding(.top, 20)

            Text("还没有添加补剂")
                .font(.title3)
                .fontWeight(.medium)

            Text("点击右上角 + 按钮\n添加你正在服用的维生素或补剂")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button {
                showingAddSheet = true
            } label: {
                Label("添加第一个补剂", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}
