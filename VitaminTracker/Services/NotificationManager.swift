import Foundation
import UserNotifications
import SwiftData

// MARK: - Notification Manager

/// 管理本地通知提醒
/// 每种补剂可以设多个提醒时间，每天重复触发
@MainActor
final class NotificationManager: NSObject, @preconcurrency UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    private let center = UNUserNotificationCenter.current()

    override private init() {
        super.init()
        center.delegate = self
    }

    // MARK: - Authorization

    /// 请求通知权限
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("❌ 通知权限请求失败: \(error.localizedDescription)")
            return false
        }
    }

    /// 检查通知权限状态
    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }

    // MARK: - Schedule Reminders

    /// 为某补剂安排所有提醒，先清旧再建新
    func rescheduleReminders(for supplement: Supplement) {
        removeReminders(for: supplement)

        guard supplement.reminderEnabled, supplement.isActive else { return }
        guard let reminderTimes = supplement.reminderTimes, !reminderTimes.isEmpty else { return }

        for reminderTime in reminderTimes {
            scheduleNotification(for: supplement, hour: reminderTime.hour, minute: reminderTime.minute)
        }
    }

    /// 移除某补剂的所有提醒
    func removeReminders(for supplement: Supplement) {
        let identifiers = reminderIdentifiers(for: supplement)
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    /// 移除全部提醒
    func removeAllReminders() {
        center.removeAllPendingNotificationRequests()
    }

    // MARK: - Private Helpers

    private func reminderIdentifiers(for supplement: Supplement) -> [String] {
        guard let times = supplement.reminderTimes else { return [] }
        return times.map { "supplement-\(supplement.id.uuidString)-\($0.hour):\($0.minute)" }
    }

    private func scheduleNotification(for supplement: Supplement, hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "该服用补剂了"
        content.body = "该服用 \(supplement.name) 了\(supplement.dosage.isEmpty ? "" : "（\(supplement.dosage)）")"
        content.sound = .default
        if #available(iOS 17.0, *) {
            content.interruptionLevel = .timeSensitive
        }

        // 每日重复触发
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

        let identifier = "supplement-\(supplement.id.uuidString)-\(hour):\(minute)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                print("❌ 添加通知失败 (\(supplement.name)): \(error.localizedDescription)")
            }
        }
    }

    /// 刷新所有活跃补剂的提醒（通常在启动或数据变更时调用）
    func refreshAllReminders(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<Supplement>(
            predicate: #Predicate { $0.isActive == true && $0.reminderEnabled == true }
        )
        guard let supplements = try? modelContext.fetch(descriptor) else { return }
        for supplement in supplements {
            rescheduleReminders(for: supplement)
        }
    }

    // MARK: - UNUserNotificationCenterDelegate

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // App 在前台时也显示横幅
        completionHandler([.banner, .sound, .badge])
    }
}
