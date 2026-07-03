import SwiftUI
import SwiftData

// MARK: - Add / Edit Supplement View

/// 添加或编辑补剂的表单页面
struct AddEditSupplementView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var editingSupplement: Supplement? = nil
    var onSave: (() -> Void)?

    // MARK: - Form State

    @State private var name: String = ""
    @State private var category: SupplementCategory = .vitamin
    @State private var dosage: String = ""
    @State private var dailyTargetCount: Int = 1
    @State private var suggestedTime: SuggestedTime = .any
    @State private var notes: String = ""
    @State private var reminderEnabled: Bool = false
    @State private var reminderHours: [Int] = []
    @State private var reminderMinutes: [Int] = []

    @State private var showingTimePicker = false
    @State private var selectedHour: Int = 9
    @State private var selectedMinute: Int = 0

    @State private var nameError: Bool = false

    private var isEditing: Bool { editingSupplement != nil }

    var body: some View {
        NavigationStack {
            Form {
                // MARK: 基本信息
                Section {
                    HStack {
                        TextField("名称（必填）", text: $name)
                            .onChange(of: name) { _, _ in nameError = false }
                        if nameError {
                            Text("必填")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }

                    Picker("类型", selection: $category) {
                        ForEach(SupplementCategory.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.systemImage)
                                .tag(cat)
                        }
                    }

                    TextField("剂量（如 1000mg、1粒）", text: $dosage)
                } header: {
                    Text("基本信息")
                }

                // MARK: 服用方案
                Section {
                    Stepper(value: $dailyTargetCount, in: 1...10) {
                        HStack {
                            Text("每日次数")
                            Spacer()
                            Text("\(dailyTargetCount) 次")
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                    }

                    Picker("推荐时间", selection: $suggestedTime) {
                        ForEach(SuggestedTime.allCases) { time in
                            Label(time.rawValue, systemImage: time.systemImage)
                                .tag(time)
                        }
                    }
                } header: {
                    Text("服用方案")
                }

                // MARK: 提醒设置
                Section {
                    Toggle(isOn: $reminderEnabled) {
                        Label("启用提醒", systemImage: "bell.fill")
                    }

                    if reminderEnabled {
                        // 已添加的提醒时间
                        ForEach(Array(zip(reminderHours, reminderMinutes).enumerated()), id: \.offset) { index, pair in
                            HStack {
                                Text(String(format: "%02d:%02d", pair.0, pair.1))
                                    .font(.body)
                                    .foregroundColor(.primary)

                                Spacer()

                                Text("每天")
                                    .font(.caption)
                                    .foregroundColor(.secondary)

                                Button {
                                    reminderHours.remove(at: index)
                                    reminderMinutes.remove(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.red.opacity(0.6))
                                }
                            }
                        }

                        // 添加时间按钮
                        Button {
                            showingTimePicker = true
                        } label: {
                            Label("添加提醒时间", systemImage: "plus.circle.fill")
                                .foregroundColor(.green)
                        }

                        if reminderHours.isEmpty && !showingTimePicker {
                            HStack {
                                Image(systemName: "info.circle")
                                    .foregroundColor(.secondary)
                                Text("至少添加一个提醒时间")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("提醒")
                } footer: {
                    if reminderEnabled {
                        Text("设置的时间每天都会触发提醒。需要通知权限才能正常使用。")
                    }
                }

                // MARK: 备注
                Section {
                    TextField("备注（如随餐服用、避免空腹）", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("备注")
                }
            }
            .navigationTitle(isEditing ? "编辑补剂" : "添加补剂")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "保存" : "添加") { save() }
                        .fontWeight(.semibold)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .sheet(isPresented: $showingTimePicker) {
                timePickerSheet
            }
            .onAppear {
                if let supplement = editingSupplement {
                    loadSupplement(supplement)
                }
            }
        }
    }

    // MARK: - Time Picker Sheet

    private var timePickerSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("选择提醒时间")
                    .font(.headline)

                HStack(spacing: 0) {
                    Picker("小时", selection: $selectedHour) {
                        ForEach(0..<24) { hour in
                            Text(String(format: "%02d", hour)).tag(hour)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 80)

                    Text(":")
                        .font(.title)
                        .fontWeight(.bold)

                    Picker("分钟", selection: $selectedMinute) {
                        ForEach(0..<60) { minute in
                            Text(String(format: "%02d", minute)).tag(minute)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 80)
                }
                .frame(height: 160)
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { showingTimePicker = false }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        reminderHours.append(selectedHour)
                        reminderMinutes.append(selectedMinute)
                        showingTimePicker = false
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.height(300)])
    }

    // MARK: - Load / Save

    private func loadSupplement(_ supplement: Supplement) {
        name = supplement.name
        category = supplement.category
        dosage = supplement.dosage
        dailyTargetCount = supplement.dailyTargetCount
        suggestedTime = supplement.suggestedTime
        notes = supplement.notes
        reminderEnabled = supplement.reminderEnabled
        reminderHours = supplement.reminderTimes?.map { $0.hour } ?? []
        reminderMinutes = supplement.reminderTimes?.map { $0.minute } ?? []
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else {
            nameError = true
            return
        }

        // 构建 ReminderTime 数组
        let times = zip(reminderHours, reminderMinutes).map { ReminderTime(hour: $0, minute: $1) }

        if let existing = editingSupplement {
            // 编辑模式
            existing.name = trimmedName
            existing.category = category
            existing.dosage = dosage.trimmingCharacters(in: .whitespaces)
            existing.dailyTargetCount = dailyTargetCount
            existing.suggestedTime = suggestedTime
            existing.notes = notes.trimmingCharacters(in: .whitespaces)
            existing.reminderEnabled = reminderEnabled

            // 更新 ReminderTimes
            if let oldTimes = existing.reminderTimes {
                for t in oldTimes { modelContext.delete(t) }
            }
            existing.reminderTimes = times
            existing.updatedAt = Date()

            try? modelContext.save()
            NotificationManager.shared.rescheduleReminders(for: existing)
        } else {
            // 创建模式
            let supplement = Supplement(
                name: trimmedName,
                category: category,
                dosage: dosage.trimmingCharacters(in: .whitespaces),
                dailyTargetCount: dailyTargetCount,
                suggestedTime: suggestedTime,
                notes: notes.trimmingCharacters(in: .whitespaces),
                reminderEnabled: reminderEnabled,
                reminderTimes: times,
                sortOrder: (try? modelContext.fetchCount(FetchDescriptor<Supplement>())) ?? 0
            )
            modelContext.insert(supplement)
            try? modelContext.save()
            NotificationManager.shared.rescheduleReminders(for: supplement)
        }

        onSave?()
        dismiss()
    }
}

#Preview {
    AddEditSupplementView()
        .modelContainer(for: [Supplement.self, IntakeRecord.self, ReminderTime.self])
}
