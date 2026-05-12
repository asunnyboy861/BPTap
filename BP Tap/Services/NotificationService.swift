import Foundation
import UserNotifications

@MainActor
final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func scheduleMorningReminder(hour: Int, minute: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "BP Tap"
        content.body = "Time for your morning blood pressure check!"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "morning-reminder", content: content, trigger: trigger)

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
        }
    }

    func scheduleEveningReminder(hour: Int, minute: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "BP Tap"
        content.body = "Time for your evening blood pressure check!"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "evening-reminder", content: content, trigger: trigger)

        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
        }
    }

    func cancelMorningReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["morning-reminder"])
    }

    func cancelEveningReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["evening-reminder"])
    }

    func scheduleReminders(morningEnabled: Bool, morningHour: Int, morningMinute: Int, eveningEnabled: Bool, eveningHour: Int, eveningMinute: Int) async {
        if morningEnabled {
            await scheduleMorningReminder(hour: morningHour, minute: morningMinute)
        } else {
            cancelMorningReminder()
        }

        if eveningEnabled {
            await scheduleEveningReminder(hour: eveningHour, minute: eveningMinute)
        } else {
            cancelEveningReminder()
        }
    }
}
