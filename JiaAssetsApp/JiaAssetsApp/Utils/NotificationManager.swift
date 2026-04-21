import UserNotifications
import SwiftUI
import Combine

@MainActor
final class NotificationManager: ObservableObject {
    static let shared = NotificationManager()

    @Published var isEnabled: Bool {
        didSet { save(); reschedule() }
    }

    /// Represents the preferred weekday (1=Sun...7=Sat), hour and minute.
    @Published var reminderTime: Date {
        didSet { save(); reschedule() }
    }

    private let defaults = UserDefaults.standard
    private let enabledKey = "jia-notification-enabled"
    private let timeKey = "jia-notification-time"

    private init() {
        let storedEnabled = defaults.object(forKey: enabledKey) as? Bool
        self.isEnabled = storedEnabled ?? true

        if let storedTime = defaults.object(forKey: timeKey) as? Date {
            self.reminderTime = storedTime
        } else {
            self.reminderTime = Self.defaultReminderTime()
        }
    }

    static func defaultReminderTime() -> Date {
        var components = DateComponents()
        components.weekday = 1 // Sunday
        components.hour = 20
        components.minute = 0
        return Calendar.current.date(from: components) ?? Date()
    }

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.isEnabled = granted
                self.reschedule()
            }
        }
    }

    func checkAuthorizationAndSchedule() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .notDetermined:
                    self.requestAuthorization()
                case .authorized:
                    self.reschedule()
                default:
                    self.isEnabled = false
                }
            }
        }
    }

    func reschedule() {
        guard isEnabled else {
            cancelAll()
            return
        }

        UNUserNotificationCenter.current().getNotificationSettings { settings in
            Task { @MainActor in
                guard settings.authorizationStatus == .authorized else { return }

                self.cancelAll()

                let calendar = Calendar.current
                let components = calendar.dateComponents([.weekday, .hour, .minute], from: self.reminderTime)
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

                let content = UNMutableNotificationContent()
                content.title = L10n.Notification.title.localized
                content.body = L10n.Notification.body.localized
                content.sound = .default

                let request = UNNotificationRequest(
                    identifier: "jia-weekly-reminder",
                    content: content,
                    trigger: trigger
                )
                UNUserNotificationCenter.current().add(request)
            }
        }
    }
4444444，么
    func cancelAll() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["jia-weekly-reminder"]
        )
    }

    private func save() {
        defaults.set(isEnabled, forKey: enabledKey)
        defaults.set(reminderTime, forKey: timeKey)
    }
}
