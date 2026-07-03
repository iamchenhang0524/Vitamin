import SwiftUI
import SwiftData

// MARK: - App Entry Point

@main
struct VitaminTrackerApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([Supplement.self, IntakeRecord.self, ReminderTime.self])
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            self.modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("❌ 无法创建 ModelContainer: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(modelContainer)
                .task {
                    // 首次启动插入示例数据
                    let context = modelContainer.mainContext
                    SupplementViewModel.insertSampleData(into: context)

                    // 请求通知权限并刷新提醒
                    let granted = await NotificationManager.shared.requestAuthorization()
                    if granted {
                        NotificationManager.shared.refreshAllReminders(modelContext: context)
                    }
                }
        }
    }
}
