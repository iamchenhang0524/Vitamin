import SwiftUI
import SwiftData
import UserNotifications
import UniformTypeIdentifiers

// MARK: - Settings View

/// 设置页 — 通知权限、数据管理、关于、免责
struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined
    @State private var showingClearAlert = false
    @State private var showingDisclaimer = false
    @State private var showingImporter = false
    @State private var exportTempURL: URL?
    @State private var importResultMessage: String?
    @State private var showingImportResult = false

    var body: some View {
        NavigationStack {
            List {
                // MARK: 通知
                Section {
                    HStack {
                        Label("通知权限", systemImage: notificationIcon)
                        Spacer()
                        Text(notificationStatusText)
                            .foregroundColor(.secondary)
                    }

                    if notificationStatus == .notDetermined || notificationStatus == .denied {
                        Button {
                            openSettings()
                        } label: {
                            Label("前往系统设置", systemImage: "gear")
                                .foregroundColor(.blue)
                        }
                    }

                    if notificationStatus == .notDetermined {
                        Button {
                            requestNotificationPermission()
                        } label: {
                            Label("请求通知权限", systemImage: "bell.badge.fill")
                                .foregroundColor(.green)
                        }
                    }
                } header: {
                    Text("通知")
                } footer: {
                    if notificationStatus == .denied {
                        Text("通知已被拒绝，请前往系统设置开启。")
                            .foregroundColor(.orange)
                    }
                }

                // MARK: 数据管理
                Section {
                    // 导出数据
                    Button {
                        exportData()
                    } label: {
                        Label("导出数据", systemImage: "square.and.arrow.up")
                    }

                    // 导入数据
                    Button {
                        showingImporter = true
                    } label: {
                        Label("导入数据", systemImage: "square.and.arrow.down")
                    }

                    // 清空数据
                    Button(role: .destructive) {
                        showingClearAlert = true
                    } label: {
                        Label("清空所有数据", systemImage: "trash")
                    }
                } header: {
                    Text("数据管理")
                } footer: {
                    Text("导出将所有补剂和记录保存为 JSON 文件。导入为增量合并，不会覆盖已有数据。清空操作不可恢复。")
                }

                // MARK: 关于
                Section {
                    HStack {
                        Label("版本", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    Button {
                        showingDisclaimer = true
                    } label: {
                        Label("医疗免责声明", systemImage: "doc.text")
                    }
                } header: {
                    Text("关于")
                }
            }
            .navigationTitle("设置")
            .onAppear {
                checkNotificationStatus()
            }
            .alert("确认清空", isPresented: $showingClearAlert) {
                Button("取消", role: .cancel) {}
                Button("确认清空", role: .destructive) { clearAllData() }
            } message: {
                Text("此操作将永久删除所有补剂和服用记录，无法恢复。确定继续吗？")
            }
            .sheet(isPresented: $showingDisclaimer) {
                disclaimerView
            }
            .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json]) { result in
                handleImportResult(result)
            }
            .alert("导入结果", isPresented: $showingImportResult) {
                Button("确定", role: .cancel) { importResultMessage = nil }
            } message: {
                if let msg = importResultMessage {
                    Text(msg)
                }
            }
        }
    }

    // MARK: - Notification

    private var notificationIcon: String {
        switch notificationStatus {
        case .authorized, .provisional, .ephemeral: "bell.fill"
        case .denied: "bell.slash.fill"
        case .notDetermined: "bell"
        @unknown default: "bell"
        }
    }

    private var notificationStatusText: String {
        switch notificationStatus {
        case .authorized, .provisional, .ephemeral: "已开启"
        case .denied: "已拒绝"
        case .notDetermined: "未请求"
        @unknown default: "未知"
        }
    }

    private func checkNotificationStatus() {
        Task {
            notificationStatus = await NotificationManager.shared.checkAuthorizationStatus()
        }
    }

    private func requestNotificationPermission() {
        Task {
            let granted = await NotificationManager.shared.requestAuthorization()
            notificationStatus = granted ? .authorized : .denied
            if granted {
                NotificationManager.shared.refreshAllReminders(modelContext: modelContext)
            }
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Data Management

    private func clearAllData() {
        NotificationManager.shared.removeAllReminders()

        // Delete all records
        do {
            try modelContext.delete(model: Supplement.self)
            try modelContext.delete(model: IntakeRecord.self)
            try modelContext.delete(model: ReminderTime.self)
            try modelContext.save()
        } catch {
            print("❌ 清空数据失败: \(error.localizedDescription)")
        }
    }

    // MARK: - Import / Export

    private func exportData() {
        do {
            let data = try DataTransferService.exportJSON(modelContext: modelContext)
            // 写入临时文件用于 ShareLink
            let tempDir = FileManager.default.temporaryDirectory
            let fileName = DataTransferService.exportFileName()
            let fileURL = tempDir.appendingPathComponent(fileName)
            try data.write(to: fileURL)
            exportTempURL = fileURL

            // 通过系统分享面板导出
            let activityVC = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootVC = windowScene.windows.first?.rootViewController {
                // 找到最顶层的 VC
                var topVC = rootVC
                while let presented = topVC.presentedViewController {
                    topVC = presented
                }
                topVC.present(activityVC, animated: true)
            }
        } catch {
            importResultMessage = "导出失败：\(error.localizedDescription)"
            showingImportResult = true
        }
    }

    private func handleImportResult(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.startAccessingSecurityScopedResource() else {
                importResultMessage = "无法访问所选文件"
                showingImportResult = true
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }

            do {
                let data = try Data(contentsOf: url)
                let stats = try DataTransferService.importJSON(from: data, modelContext: modelContext)
                // 刷新提醒
                NotificationManager.shared.refreshAllReminders(modelContext: modelContext)
                importResultMessage = "导入成功！补剂 \(stats.supplements) 个，记录 \(stats.records) 条"
            } catch let error as DecodingError {
                importResultMessage = "文件格式不正确，请选择 Vitamin Tracker 导出的 JSON 文件"
                print("Import decode error: \(error)")
            } catch {
                importResultMessage = "导入失败：\(error.localizedDescription)"
            }
            showingImportResult = true

        case .failure(let error):
            importResultMessage = "文件选择失败：\(error.localizedDescription)"
            showingImportResult = true
        }
    }

    // MARK: - Disclaimer View

    private var disclaimerView: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)

                    Text("医疗免责声明")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)

                    Text(disclaimerText)
                        .font(.body)
                        .foregroundColor(.primary)
                        .lineSpacing(6)

                    Divider()

                    Text("数据隐私")
                        .font(.headline)

                    Text(privacyText)
                        .font(.body)
                        .foregroundColor(.primary)
                        .lineSpacing(6)
                }
                .padding()
            }
            .navigationTitle("免责声明")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") { showingDisclaimer = false }
                }
            }
        }
    }

    private let disclaimerText = """
    本 App（Vitamin Tracker）仅用于个人维生素和补剂的服用记录与提醒，旨在帮助用户追踪日常健康习惯。

    重要提示：

    1. 本 App 不提供任何形式的医疗诊断、治疗建议或健康评估。
    2. 关于维生素、补剂、矿物质或药物的使用剂量、频率和适用性，请务必咨询具备资质的医生或专业医疗人员。
    3. 个体对维生素和补剂的需求和反应各不相同。本 App 中的任何信息都不应被视为对特定产品的推荐或背书。
    4. 如果您正在服用处方药物、怀孕、哺乳或有任何健康问题，使用任何补剂之前请先咨询医生。
    5. 过量服用某些维生素和矿物质可能导致健康风险。请遵循产品标签和专业医疗建议。
    6. 本 App 的开发者不对因使用本 App 而产生的任何健康问题或后果承担责任。

    使用本 App 即表示您已阅读并理解以上免责声明。
    """

    private let privacyText = """
    隐私承诺：

    • 所有数据仅保存在您的设备本地
    • 本 App 不会收集、上传或分享您的任何个人健康数据
    • 本 App 不需要账号注册或登录
    • 本 App 不包含任何形式的健康数据追踪器或分析 SDK
    • 您可以随时通过设置页清空所有数据
    • 删除 App 将永久清除所有本地数据
    """
}

#Preview {
    SettingsView()
        .modelContainer(for: [Supplement.self, IntakeRecord.self, ReminderTime.self])
}
